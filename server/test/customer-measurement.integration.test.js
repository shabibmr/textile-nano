'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');
const { randomUUID } = require('node:crypto');

const enabled = process.env.RUN_DATABASE_INTEGRATION === 'true';

test('saved customer measurements feed a new tailor work order', { skip: !enabled }, async () => {
    const { requireDisposableSchema } = require('../src/services/databaseLifecycle');
    requireDisposableSchema(process.env);
    const jwt = require('jsonwebtoken');
    const { app } = require('../src/index');
    const models = require('../src/models');
    const server = app.listen(0, '127.0.0.1');
    await once(server, 'listening');
    const base = `http://127.0.0.1:${server.address().port}/api`;
    const stamp = Date.now();
    const cleanup = [];

    async function make(model, values) {
        const record = await model.create(values);
        cleanup.push(() => record.destroy());
        return record;
    }

    try {
        const user = await make(models.User, { username: `meas-${stamp}`, passwordHash: 'unused', isActive: true });
        const token = jwt.sign({ id: user.userId }, process.env.JWT_SECRET);
        const call = async (method, path, body) => {
            const response = await fetch(base + path, {
                method,
                headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
                body: body === undefined ? undefined : JSON.stringify(body)
            });
            return { status: response.status, json: await response.json() };
        };

        const company = await make(models.Company, { companyName: `Meas ${stamp}` });
        const branch = await make(models.Branch, {
            companyId: company.companyId, branchName: `Meas ${stamp}`, branchCode: `M${stamp}`.slice(0, 20)
        });
        await make(models.FiscalYear, {
            yearName: `MF${stamp}`.slice(0, 20), startDate: '2026-04-01', endDate: '2027-03-31', isActive: true
        });
        await make(models.BranchVoucherConfig, {
            branchId: branch.branchId, voucherName: 'Tailor Work Order',
            prefix: `M${String(stamp).slice(-8)}`, lastNumber: 0, numberPadding: 4
        });
        const customer = await make(models.Contact, { contactName: `Meas customer ${stamp}`, contactType: 'Customer' });
        const tailor = await make(models.Contact, { contactName: `Meas tailor ${stamp}`, contactType: 'Vendor' });
        const customerLedger = await make(models.Ledger, { ledgerName: `Meas cust ${stamp}`, contactId: customer.contactId });
        const tailorLedger = await make(models.Ledger, { ledgerName: `Meas tail ${stamp}`, contactId: tailor.contactId });
        const item = await make(models.Item, { itemName: `Meas kandoora ${stamp}` });
        const chest = await make(models.MeasurementPoint, { itemId: item.itemId, pointName: ' chest ' });
        const back = await make(models.MeasurementPoint, { itemId: item.itemId, pointName: 'Back Length' });
        cleanup.push(() => models.CustomerMeasurement.destroy({ where: { contactId: customer.contactId } }));

        const path = `/contacts/${customer.contactId}/measurements`;
        const record = (chestMicrometres, extra = []) => ({
            id: randomUUID(),
            template_id: 'kandoora',
            template_version: 1,
            values: [{ field_id: 'chest', label: 'Chest', micrometres: chestMicrometres }, ...extra],
            style: { neck: 'stand_collar' },
            stitching: [{ id: 'basic', name: 'Basic stitching', base_price: 5000, description: '' }],
            notes: 'loose fit'
        });
        const backLength = { field_id: 'backLength', label: 'Back length', micrometres: 25400 * 56 };

        assert.deepEqual((await call('GET', path)).json, []);
        assert.equal((await call('GET', '/contacts/0/measurements')).status, 404);
        for (const bad of [
            { ...record(1), id: '' },
            { ...record(1), values: [] },
            record(0),
            record(1.5),
            record(1, [{ field_id: 'chest', label: 'Chest', micrometres: 2 }]),
            { ...record(1), style: [] },
            { ...record(1), stitching: 'basic' }
        ]) {
            assert.equal((await call('POST', path, bad)).status, 400, JSON.stringify(bad));
        }

        const orderBody = {
            branch_id: branch.branchId,
            customer_contact_id: customer.contactId,
            customer_ledger_id: customerLedger.ledgerId,
            tailor_contact_id: tailor.contactId,
            tailor_ledger_id: tailorLedger.ledgerId,
            customer_price: 200,
            stitching_rate: 50,
            expected_delivery: '2027-01-10',
            finished_item_id: item.itemId
        };
        const order = () => call('POST', '/transactions/tailor-work-orders', orderBody);

        const nothingSaved = await order();
        assert.equal(nothingSaved.status, 400);
        assert.match(nothingSaved.json.error, /one length for every measurement point/);

        // 40 1/8 in, without a back length.
        const first = record(1019175);
        const saved = await call('POST', path, first);
        assert.equal(saved.status, 201, JSON.stringify(saved.json));
        assert.equal(saved.json.id, first.id);
        assert.deepEqual(saved.json.values, first.values);
        assert.deepEqual(saved.json.style, first.style);
        assert.deepEqual(saved.json.stitching, first.stitching);
        assert.ok(saved.json.created_at);
        assert.equal((await call('POST', path, first)).status, 409);

        const missing = await order();
        assert.equal(missing.status, 400);
        assert.match(missing.json.error, /Back Length/);

        const second = record(25400 * 42, [backLength]);
        assert.equal((await call('POST', path, second)).status, 201);
        assert.deepEqual((await call('GET', path)).json.map((row) => row.id), [second.id, first.id]);

        const created = await order();
        assert.equal(created.status, 201, JSON.stringify(created.json));
        cleanup.push(async () => {
            await models.TailorWorkOrderMeasurement.destroy({ where: { orderId: created.json.id } });
            await models.TailorWorkOrder.destroy({ where: { id: created.json.id } });
            await models.SalesVoucherMain.destroy({ where: { id: created.json.sales_voucher_id } });
            await models.PurchaseVoucherMain.destroy({ where: { id: created.json.purchase_voucher_id } });
        });
        assert.deepEqual(
            created.json.measurements.map((row) => [row.point_id, Number(row.length)]),
            [[chest.pointId, 42], [back.pointId, 56]]
        );
    } finally {
        for (const undo of cleanup.reverse()) await undo();
        server.close();
        await models.sequelize.close();
    }
});
