'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');

const enabled = process.env.RUN_DATABASE_INTEGRATION === 'true';

test('shop screens and tailor work order create through HTTP', { skip: !enabled }, async () => {
    const { requireDisposableSchema } = require('../src/services/databaseLifecycle');
    requireDisposableSchema(process.env);
    const bcrypt = require('bcryptjs');
    const jwt = require('jsonwebtoken');
    const { app } = require('../src/index');
    const models = require('../src/models');
    const server = app.listen(0, '127.0.0.1');
    await once(server, 'listening');
    const base = `http://127.0.0.1:${server.address().port}`;
    const stamp = Date.now();
    const user = await models.User.create({
        username: `shop-${stamp}`,
        passwordHash: await bcrypt.hash('password1', 4),
        isActive: true
    });
    const token = jwt.sign({ id: user.userId }, process.env.JWT_SECRET);
    const created = [];

    async function call(method, path, body) {
        const response = await fetch(base + path, {
            method,
            headers: {
                Authorization: `Bearer ${token}`,
                'Content-Type': 'application/json'
            },
            body: body === undefined ? undefined : JSON.stringify(body)
        });
        const text = await response.text();
        let json = null;
        if (text) {
            try { json = JSON.parse(text); } catch { json = text; }
        }
        return { status: response.status, json };
    }

    try {
        const contact = await call('POST', '/api/contacts', {
            contact_name: 'Asha',
            contact_type: 'Customer',
            email: 'asha@example.com',
            phone: '999',
            gstin: '27AAAAA0000A1Z5'
        });
        assert.equal(contact.status, 201);
        assert.equal(contact.json.contact_name, 'Asha');
        assert.equal(contact.json.contact_type, 'Customer');
        const partyLedgers = async (contactId) => (await call('GET', '/api/ledgers')).json
            .filter((row) => row.contact_id === contactId);
        const [ownLedger, extra] = await partyLedgers(contact.json.contact_id);
        assert.equal(extra, undefined);
        assert.equal(ownLedger.ledger_type, 'Customer');
        assert.equal(ownLedger.group.groupName, 'Sundry Debtors');
        const supplier = await call('POST', '/api/contacts', { contact_name: 'Asha', contact_type: 'Vendor' });
        const [supplierLedger] = await partyLedgers(supplier.json.contact_id);
        assert.equal(supplierLedger.ledger_type, 'Vendor');
        assert.equal(supplierLedger.group.groupName, 'Sundry Creditors');
        assert.notEqual(supplierLedger.ledger_name, ownLedger.ledger_name);
        const contacts = await call('GET', '/api/contacts');
        assert.equal(contacts.json.find((row) => row.contact_id === contact.json.contact_id).contact_name, 'Asha');
        const renamed = await call('PUT', `/api/contacts/${contact.json.contact_id}`, { contact_name: 'Asha R' });
        assert.equal(renamed.json.contact_name, 'Asha R');
        const oneContact = await call('GET', `/api/contacts/${contact.json.contact_id}`);
        assert.equal(oneContact.json.email, 'asha@example.com');
        assert.equal((await call('DELETE', `/api/contacts/${contact.json.contact_id}`)).status, 200);
        assert.equal((await call('GET', `/api/contacts/${contact.json.contact_id}`)).status, 404);
        assert.deepEqual(await partyLedgers(contact.json.contact_id), []);
        await models.Ledger.update({ openingBalanceValue: 10 }, { where: { ledgerId: supplierLedger.ledger_id } });
        assert.equal((await call('DELETE', `/api/contacts/${supplier.json.contact_id}`)).status, 409);
        assert.equal((await partyLedgers(supplier.json.contact_id)).length, 1);
        await models.Ledger.update({ openingBalanceValue: 0 }, { where: { ledgerId: supplierLedger.ledger_id } });
        assert.equal((await call('DELETE', `/api/contacts/${supplier.json.contact_id}`)).status, 200);

        const department = await call('POST', '/api/departments', { deptName: 'Cutting' });
        assert.equal(department.status, 201);
        assert.equal(department.json.deptName, 'Cutting');
        assert.equal(typeof department.json.deptId, 'number');
        const departments = await call('PUT', `/api/departments/${department.json.deptId}`, { deptName: 'Stitching', headEmployeeId: null });
        assert.equal(departments.json.deptName, 'Stitching');
        assert.equal((await call('GET', '/api/departments')).json.some((row) => row.deptId === department.json.deptId), true);
        assert.equal((await call('DELETE', `/api/departments/${department.json.deptId}`)).status, 200);

        const designation = await call('POST', '/api/designations', { designationName: 'Cutter', description: 'Cuts cloth' });
        assert.equal(designation.json.designationName, 'Cutter');
        const designationUpdate = await call('PUT', `/api/designations/${designation.json.designationId}`, {
            designationName: 'Master cutter',
            parentDesignationId: null,
            description: 'Leads cutting'
        });
        assert.equal(designationUpdate.json.description, 'Leads cutting');
        assert.equal((await call('DELETE', `/api/designations/${designation.json.designationId}`)).status, 200);

        const group = await call('POST', '/api/user-groups', { groupName: 'Floor', description: 'Shop floor', isActive: true });
        assert.equal(group.json.groupName, 'Floor');
        assert.equal(group.json.isActive, true);
        const groupUpdate = await call('PUT', `/api/user-groups/${group.json.groupId}`, { groupName: 'Floor lead', isActive: false });
        assert.equal(groupUpdate.json.groupName, 'Floor lead');
        assert.equal(groupUpdate.json.isActive, false);
        assert.equal((await call('DELETE', `/api/user-groups/${group.json.groupId}`)).status, 200);

        const item = await call('POST', '/api/items', { item_name: 'Cloth' });
        assert.equal(item.status, 201);
        assert.equal(item.json.item_name, 'Cloth');
        assert.equal(item.json.itemName, 'Cloth');
        const itemId = item.json.item_id;
        assert.equal(item.json.itemId, itemId);
        const itemUpdate = await call('PUT', `/api/items/${itemId}`, {
            item_name: 'Renamed cloth',
            item_code: `C-${stamp}`,
            sku_code: `S-${stamp}`
        });
        assert.equal(itemUpdate.json.item_name, 'Renamed cloth');
        assert.equal(itemUpdate.json.itemName, 'Renamed cloth');
        assert.equal(itemUpdate.json.item_code, `C-${stamp}`);
        assert.equal(itemUpdate.json.sku_code, `S-${stamp}`);
        const itemRead = await call('GET', `/api/items/${itemId}`);
        assert.equal(itemRead.json.item_id, itemId);
        assert.equal(itemRead.json.itemId, itemId);
        assert.equal(itemRead.json.item_code, `C-${stamp}`);
        assert.equal(itemRead.json.itemCode, `C-${stamp}`);

        const ledger = await call('POST', '/api/ledgers', { ledger_name: 'Cash counter' });
        assert.equal(ledger.status, 201);
        assert.equal(ledger.json.ledger_name, 'Cash counter');
        const ledgerId = ledger.json.ledger_id;
        assert.equal(ledger.json.ledgerId, ledgerId);
        const ledgerUpdate = await call('PUT', `/api/ledgers/${ledgerId}`, {
            ledger_name: 'Cash drawer',
            opening_balance_value: 25,
            is_active: true
        });
        assert.equal(ledgerUpdate.json.ledger_name, 'Cash drawer');
        assert.equal(ledgerUpdate.json.ledgerName, 'Cash drawer');
        assert.equal(ledgerUpdate.json.is_active === true || ledgerUpdate.json.is_active === 1, true);
        assert.equal(ledgerUpdate.json.isActive === true || ledgerUpdate.json.isActive === 1, true);
        const ledgerRead = await call('GET', `/api/ledgers/${ledgerId}`);
        assert.equal(ledgerRead.json.ledger_id, ledgerId);
        assert.equal(ledgerRead.json.ledgerId, ledgerId);
        assert.equal(Number(ledgerRead.json.opening_balance_value), 25);
        assert.equal(Number(ledgerRead.json.openingBalanceValue), 25);

        const color = await call('POST', '/api/item-properties', { prop_name: `Color ${stamp}` });
        assert.equal(color.status, 201);
        assert.equal(color.json.prop_name, `Color ${stamp}`);
        assert.equal(color.json.value, undefined);
        assert.equal((await call('POST', '/api/item-properties', { prop_name: `Color ${stamp}` })).status, 409);
        const renamedColor = await call('PUT', `/api/item-properties/${color.json.prop_id}`, { prop_name: `Shade ${stamp}` });
        assert.equal(renamedColor.json.prop_name, `Shade ${stamp}`);
        assert.equal((await call('PUT', `/api/item-properties/${color.json.prop_id}`, { prop_name: `Shade ${stamp}`, value: 'blue' })).status, 400);
        assert.equal((await call('GET', '/api/item-properties')).json.some((row) => row.prop_id === color.json.prop_id), true);
        assert.equal((await call('DELETE', `/api/item-properties/${color.json.prop_id}`)).status, 200);

        const point = await call('POST', `/api/items/${itemId}/measurement-points`, { point_name: 'Chest' });
        assert.equal(point.status, 201);
        assert.equal(point.json.point_name, 'Chest');
        const points = await call('GET', `/api/items/${itemId}/measurement-points`);
        assert.equal(points.json.length, 1);
        const pointRename = await call('PUT', `/api/measurement-points/${point.json.point_id}`, { point_name: 'Bust' });
        assert.equal(pointRename.json.point_name, 'Bust');
        assert.equal((await call('DELETE', `/api/measurement-points/${point.json.point_id}`)).status, 200);
        assert.equal((await call('GET', `/api/items/${itemId}/measurement-points`)).json.length, 0);

        const company = await models.Company.create({ companyName: `Shop ${stamp}` });
        const branch = await models.Branch.create({
            companyId: company.companyId,
            branchName: `Branch ${stamp}`,
            branchCode: `B${stamp}`.slice(0, 20)
        });
        const customer = await models.Contact.create({ contactName: `Customer ${stamp}`, contactType: 'Customer' });
        const tailor = await models.Contact.create({ contactName: `Tailor ${stamp}`, contactType: 'Vendor' });
        const other = await models.Contact.create({ contactName: `Other ${stamp}`, contactType: 'Customer' });
        const customerLedger = await models.Ledger.create({ ledgerName: `Cust ${stamp}`, contactId: customer.contactId });
        const tailorLedger = await models.Ledger.create({ ledgerName: `Tail ${stamp}`, contactId: tailor.contactId });
        const otherLedger = await models.Ledger.create({ ledgerName: `Oth ${stamp}`, contactId: other.contactId });
        const finished = await models.Item.create({ itemName: `Suit ${stamp}` });
        created.push(
            () => models.Item.destroy({ where: { itemId: finished.itemId } }),
            () => models.Ledger.destroy({ where: { ledgerId: [customerLedger.ledgerId, tailorLedger.ledgerId, otherLedger.ledgerId] } }),
            () => models.Contact.destroy({ where: { contactId: [customer.contactId, tailor.contactId, other.contactId] } }),
            () => models.Branch.destroy({ where: { branchId: branch.branchId } }),
            () => models.Company.destroy({ where: { companyId: company.companyId } })
        );

        const orderBody = {
            branch_id: branch.branchId,
            customer_contact_id: customer.contactId,
            customer_ledger_id: customerLedger.ledgerId,
            tailor_contact_id: tailor.contactId,
            tailor_ledger_id: tailorLedger.ledgerId,
            customer_price: 2000,
            stitching_rate: 400,
            expected_delivery: '2026-12-31',
            finished_item_id: finished.itemId
        };
        assert.equal((await call('POST', '/api/transactions/tailor-work-orders', orderBody)).status, 400);
        const fiscalYear = await models.FiscalYear.create({
            yearName: `FY${stamp}`.slice(0, 20),
            startDate: '2026-04-01',
            endDate: '2027-03-31',
            isActive: true
        });
        created.push(() => fiscalYear.destroy());
        assert.equal((await call('POST', '/api/transactions/tailor-work-orders', orderBody)).status, 400);
        assert.equal((await call('POST', '/api/transactions/tailor-work-orders', {
            ...orderBody,
            tailor_contact_id: customer.contactId,
            tailor_ledger_id: customerLedger.ledgerId
        })).status, 400);

        const config = await models.BranchVoucherConfig.create({
            branchId: branch.branchId,
            voucherName: 'Tailor Work Order',
            prefix: 'TWO',
            lastNumber: 0,
            numberPadding: 4
        });
        created.push(() => config.destroy());
        assert.equal((await call('POST', '/api/transactions/tailor-work-orders', {
            ...orderBody,
            customer_ledger_id: otherLedger.ledgerId
        })).status, 400);
        assert.equal((await call('POST', '/api/transactions/tailor-work-orders', {
            ...orderBody,
            finished_item_id: 0
        })).status, 400);
        assert.equal((await call('GET', '/api/transactions/tailor-work-orders')).json.length, 0);
        assert.equal((await call('GET', '/api/transactions/work-orders')).status, 200);

        const order = await call('POST', '/api/transactions/tailor-work-orders', orderBody);
        assert.equal(order.status, 201, JSON.stringify(order.json));
        assert.equal(order.json.voucher_no, 'TWO-0001');
        assert.equal(order.json.status, 'Draft');
        assert.equal(order.json.customer_amount_due, 2000);
        assert.equal(order.json.tailor_amount_due, 400);
        assert.equal(order.json.quantity, undefined);
        const sales = await call('GET', `/api/transactions/sales-vouchers/${order.json.sales_voucher_id}`);
        const purchase = await call('GET', `/api/transactions/purchase-vouchers/${order.json.purchase_voucher_id}`);
        assert.equal(Number(sales.json.totalAmount), 2000);
        assert.equal(Number(sales.json.ledgerId), customerLedger.ledgerId);
        assert.equal(Number(purchase.json.totalAmount), 400);
        assert.equal(Number(purchase.json.ledgerId), tailorLedger.ledgerId);
        assert.equal((await call('POST', '/api/transactions/tailor-work-orders', { ...orderBody, quantity: 2 })).status, 400);
        assert.equal((await call('GET', '/api/transactions/tailor-work-orders')).json.length, 1);

        created.push(async () => {
            await models.TailorWorkOrder.destroy({ where: { id: order.json.id } });
            await models.SalesVoucherMain.destroy({ where: { id: order.json.sales_voucher_id } });
            await models.PurchaseVoucherMain.destroy({ where: { id: order.json.purchase_voucher_id } });
        });
        created.push(() => models.Item.destroy({ where: { itemId } }));
        created.push(() => models.Ledger.destroy({ where: { ledgerId } }));
    } finally {
        for (const destroy of created.reverse()) {
            try { await destroy(); } catch { /* leave the disposable database for the next run */ }
        }
        try { await user.destroy(); } catch { /* user may already be gone */ }
        await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        await models.sequelize.close();
    }
});
