'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');

const enabled = process.env.RUN_DATABASE_INTEGRATION === 'true';

test('editing and cancelling invoices puts stock back', { skip: !enabled }, async () => {
    const { requireDisposableSchema } = require('../src/services/databaseLifecycle');
    requireDisposableSchema(process.env);
    const jwt = require('jsonwebtoken');
    const { app } = require('../src/index');
    const models = require('../src/models');
    const stockService = require('../src/services/stockService');
    const server = app.listen(0, '127.0.0.1');
    await once(server, 'listening');
    const base = `http://127.0.0.1:${server.address().port}`;
    const stamp = Date.now();
    const user = await models.User.create({ username: `stock-${stamp}`, passwordHash: 'x', isActive: true });
    const token = jwt.sign({ id: user.userId }, process.env.JWT_SECRET);
    const company = await models.Company.create({ companyName: `Stock ${stamp}` });
    const branch = await models.Branch.create({ branchName: `Stock ${stamp}`, companyId: company.companyId });
    const godown = await models.Godown.create({ godownName: `Stock ${stamp}` });
    const uom = await models.Uom.create({ uomName: `U${stamp}`, uomSymbol: 'u' });
    const item = await models.Item.create({ itemName: `Cloth ${stamp}` });
    const vouchers = [];

    async function call(method, path, body) {
        const response = await fetch(base + path, {
            method,
            headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
            body: body === undefined ? undefined : JSON.stringify(body)
        });
        return { status: response.status, json: await response.json() };
    }

    const lines = (quantity) => [{
        itemId: item.itemId,
        uomId: uom.uomId,
        godownId: godown.godownId,
        quantity,
        rate: 10,
        grossAmount: quantity * 10,
        netAmount: quantity * 10
    }];
    const stock = () => stockService.getStockBalance(item.itemId, godown.godownId);
    let onHand = 0;

    try {
        for (const [path, model, lineModel, sign] of [
            ['/api/transactions/sales-vouchers', models.SalesVoucherMain, models.SalesVoucherLineItems, -1],
            ['/api/transactions/purchase-vouchers', models.PurchaseVoucherMain, models.PurchaseVoucherLineItems, 1]
        ]) {
            if (sign < 0) {
                const refused = await call('POST', path, {
                    voucherNo: `ST${stamp}-short`,
                    voucherDate: '2026-06-01',
                    branchId: branch.branchId,
                    fiscalYear: '2026-27',
                    totalAmount: 10,
                    lineItems: lines(1)
                });
                assert.equal(refused.status, 400, JSON.stringify(refused.json));
                assert.match(refused.json.error, /Not enough stock/);
                await stockService.updateStock(
                    [{ itemId: item.itemId, godownId: godown.godownId, quantity: 20 }],
                    'IN',
                    { voucherDate: '2026-06-01' }
                );
                onHand += 20;
            }
            const created = await call('POST', path, {
                voucherNo: `ST${stamp}${sign}`,
                voucherDate: '2026-06-01',
                branchId: branch.branchId,
                fiscalYear: '2026-27',
                totalAmount: 30,
                lineItems: lines(3)
            });
            assert.equal(created.status, 201, JSON.stringify(created.json));
            vouchers.push([model, lineModel, created.json.id]);
            onHand += 3 * sign;
            assert.equal(await stock(), onHand);

            const edited = await call('PUT', `${path}/${created.json.id}`, { lineItems: lines(5) });
            assert.equal(edited.status, 200, JSON.stringify(edited.json));
            onHand += 2 * sign;
            assert.equal(await stock(), onHand);

            const cancelled = await call('DELETE', `${path}/${created.json.id}`);
            assert.equal(cancelled.status, 200, JSON.stringify(cancelled.json));
            onHand -= 5 * sign;
            assert.equal(await stock(), onHand);
            assert.equal(Boolean((await model.findByPk(created.json.id)).isCancelled), true);

            assert.equal((await call('DELETE', `${path}/${created.json.id}`)).status, 400);
            assert.equal(await stock(), onHand);
        }
    } finally {
        server.closeAllConnections();
        server.close();
        try {
            await models.StockLedger.destroy({ where: { itemId: item.itemId } });
            for (const [main, lineModel, id] of vouchers) {
                await lineModel.destroy({ where: { mainId: id } });
                await main.destroy({ where: { id } });
            }
            for (const row of [item, uom, godown, branch, company, user]) await row.destroy();
        } finally {
            await models.sequelize.close();
        }
    }
});
