'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');

const enabled = process.env.RUN_DATABASE_INTEGRATION === 'true';

function addDays(iso, days) {
    const [year, month, day] = String(iso).slice(0, 10).split('-').map(Number);
    const date = new Date(Date.UTC(year, month - 1, day));
    date.setUTCDate(date.getUTCDate() + days);
    return date.toISOString().slice(0, 10);
}

function balances(statement) {
    return statement.lines.map((line) => line.running_balance);
}

test('tailor work order lifecycle through HTTP', { skip: !enabled }, async () => {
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
        username: `life-${stamp}`,
        passwordHash: await bcrypt.hash('password1', 4),
        isActive: true
    });
    const token = jwt.sign({ id: user.userId }, process.env.JWT_SECRET);
    const created = [];
    const tracked = { orders: [], receipts: [], payments: [], sales: [], purchases: [], itemId: null };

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
        const company = await models.Company.create({ companyName: `Life ${stamp}` });
        const branch = await models.Branch.create({
            companyId: company.companyId,
            branchName: `Life branch ${stamp}`,
            branchCode: `L${stamp}`.slice(0, 20)
        });
        const fiscalYear = await models.FiscalYear.create({
            yearName: `LF${stamp}`.slice(0, 20),
            startDate: '2026-04-01',
            endDate: '2027-03-31',
            isActive: true
        });
        const config = await models.BranchVoucherConfig.create({
            branchId: branch.branchId,
            voucherName: 'Tailor Work Order',
            prefix: `L${String(stamp).slice(-8)}`,
            lastNumber: 0,
            numberPadding: 4
        });
        const customer = await models.Contact.create({ contactName: `Life customer ${stamp}`, contactType: 'Customer' });
        const tailor = await models.Contact.create({ contactName: `Life tailor ${stamp}`, contactType: 'Vendor' });
        const customerLedger = await models.Ledger.create({
            ledgerName: `Life cust ${stamp}`,
            contactId: customer.contactId,
            openingBalanceValue: 15,
            openingBalanceType: 'Dr'
        });
        const otherCustomerLedger = await models.Ledger.create({
            ledgerName: `Life cust 2 ${stamp}`,
            contactId: customer.contactId
        });
        const tailorLedger = await models.Ledger.create({
            ledgerName: `Life tail ${stamp}`,
            contactId: tailor.contactId,
            openingBalanceValue: 7,
            openingBalanceType: 'Cr'
        });
        const plainTailorLedger = await models.Ledger.create({
            ledgerName: `Life plain tail ${stamp}`,
            contactId: tailor.contactId
        });
        const cash = await models.Ledger.create({
            ledgerName: `Life cash ${stamp}`,
            isCashAccount: true,
            openingBalanceValue: 3,
            openingBalanceType: 'Dr'
        });
        const metre = await models.Uom.create({ uomName: `Metre ${stamp}` });
        const finished = await models.Item.create({ itemName: `Kurta ${stamp}` });
        tracked.itemId = finished.itemId;
        const plain = await models.Item.create({ itemName: `Plain ${stamp}` });
        const cloth = await models.Item.create({ itemName: `Cloth ${stamp}` });
        created.push(
            () => models.Item.destroy({ where: { itemId: [finished.itemId, plain.itemId, cloth.itemId] } }),
            () => models.Uom.destroy({ where: { uomId: metre.uomId } }),
            () => models.Ledger.destroy({ where: { ledgerId: [customerLedger.ledgerId, otherCustomerLedger.ledgerId, tailorLedger.ledgerId, plainTailorLedger.ledgerId, cash.ledgerId] } }),
            () => models.Contact.destroy({ where: { contactId: [customer.contactId, tailor.contactId] } }),
            () => config.destroy(),
            () => fiscalYear.destroy(),
            () => models.Branch.destroy({ where: { branchId: branch.branchId } }),
            () => models.Company.destroy({ where: { companyId: company.companyId } })
        );
        created.push(async () => {
            const receiptIds = tracked.receipts;
            const paymentIds = tracked.payments;
            if (receiptIds.length || paymentIds.length) {
                await models.TransactionLedgers.destroy({ where: { transactionId: [...receiptIds, ...paymentIds] } });
            }
            if (receiptIds.length) await models.ReceiptVoucherLineLedgers.destroy({ where: { mainId: receiptIds } });
            if (paymentIds.length) await models.PaymentVoucherLineLedgers.destroy({ where: { mainId: paymentIds } });
            if (tracked.orders.length) {
                await models.TailorWorkOrderReceipt.destroy({ where: { orderId: tracked.orders } });
                await models.TailorWorkOrderPayment.destroy({ where: { orderId: tracked.orders } });
                await models.TailorWorkOrderMeasurement.destroy({ where: { orderId: tracked.orders } });
                await models.TailorWorkOrderMaterial.destroy({ where: { orderId: tracked.orders } });
                await models.TailorWorkOrder.destroy({ where: { id: tracked.orders } });
            }
            if (tracked.sales.length) await models.SalesVoucherMain.destroy({ where: { id: tracked.sales } });
            if (tracked.purchases.length) await models.PurchaseVoucherMain.destroy({ where: { id: tracked.purchases } });
            if (receiptIds.length) await models.ReceiptVoucherMain.destroy({ where: { id: receiptIds } });
            if (paymentIds.length) await models.PaymentVoucherMain.destroy({ where: { id: paymentIds } });
            if (tracked.itemId) await models.MeasurementPoint.destroy({ where: { itemId: tracked.itemId } });
        });

        const chest = await call('POST', `/api/items/${finished.itemId}/measurement-points`, { point_name: 'Chest' });
        const waist = await call('POST', `/api/items/${finished.itemId}/measurement-points`, { point_name: 'Waist' });
        assert.equal(chest.status, 201);
        assert.equal(waist.status, 201);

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
        const stockBefore = {
            current: (await call('GET', '/api/transactions/current-stock')).json.total,
            journals: (await call('GET', '/api/transactions/stock-journals')).json.total,
            issues: (await call('GET', '/api/transactions/stock-issue-requests')).json.total
        };
        const salesBefore = (await call('GET', `/api/transactions/sales-vouchers?branchId=${branch.branchId}`)).json.total;
        const purchasesBefore = (await call('GET', `/api/transactions/purchase-vouchers?branchId=${branch.branchId}`)).json.total;

        const missingLength = await call('POST', '/api/transactions/tailor-work-orders', {
            ...orderBody,
            measurements: [{ point_id: chest.json.point_id, length: 40 }]
        });
        assert.equal(missingLength.status, 400);
        assert.equal((await call('GET', '/api/transactions/tailor-work-orders')).json.some((row) => row.branch_id === branch.branchId), false);

        const plainBody = {
            ...orderBody,
            finished_item_id: plain.itemId,
            tailor_ledger_id: plainTailorLedger.ledgerId,
            raw_materials: []
        };
        const plainOrder = await call('POST', '/api/transactions/tailor-work-orders', plainBody);
        assert.equal(plainOrder.status, 201, JSON.stringify(plainOrder.json));
        assert.equal(plainOrder.json.measurements.length, 0);
        assert.equal(plainOrder.json.raw_materials.length, 0);
        assert.equal(plainOrder.json.voucher_no, `L${String(stamp).slice(-8)}-0001`);
        tracked.orders.push(plainOrder.json.id);
        tracked.sales.push(plainOrder.json.sales_voucher_id);
        tracked.purchases.push(plainOrder.json.purchase_voucher_id);

        const createdOrder = await call('POST', '/api/transactions/tailor-work-orders', {
            ...orderBody,
            measurements: [
                { point_id: chest.json.point_id, length: 40 },
                { point_id: waist.json.point_id, length: 32 }
            ],
            raw_materials: [{ item_id: cloth.itemId, uom_id: metre.uomId, quantity: 2.5 }]
        });
        assert.equal(createdOrder.status, 201, JSON.stringify(createdOrder.json));
        const orderId = createdOrder.json.id;
        tracked.orders.push(orderId);
        tracked.sales.push(createdOrder.json.sales_voucher_id);
        tracked.purchases.push(createdOrder.json.purchase_voucher_id);
        assert.equal(createdOrder.json.voucher_no, `L${String(stamp).slice(-8)}-0002`);
        assert.equal(createdOrder.json.status, 'Draft');
        assert.equal(createdOrder.json.customer_amount_due, 2000);
        assert.equal(createdOrder.json.tailor_amount_due, 400);
        assert.equal(createdOrder.json.raw_materials[0].item_id, cloth.itemId);
        assert.equal(createdOrder.json.raw_materials[0].uom_id, metre.uomId);
        assert.equal(createdOrder.json.raw_materials[0].quantity, 2.5);
        assert.deepEqual(
            createdOrder.json.measurements.map((row) => row.point_name).sort(),
            ['Chest', 'Waist']
        );

        const sleeve = await call('POST', `/api/items/${finished.itemId}/measurement-points`, { point_name: 'Sleeve' });
        const addedLater = await call('PUT', `/api/transactions/tailor-work-orders/${orderId}`, {
            measurements: [
                { point_id: chest.json.point_id, length: 40 },
                { point_id: waist.json.point_id, length: 32 },
                { point_id: sleeve.json.point_id, length: 24 }
            ]
        });
        assert.equal(addedLater.status, 400);
        const afterNewPoint = await call('GET', `/api/transactions/tailor-work-orders/${orderId}`);
        assert.equal(afterNewPoint.json.measurements.length, 2);
        const renamed = await call('PUT', `/api/measurement-points/${chest.json.point_id}`, { point_name: 'Bust' });
        assert.equal(renamed.status, 200);
        const afterRename = await call('GET', `/api/transactions/tailor-work-orders/${orderId}`);
        assert.equal(afterRename.json.measurements.some((row) => row.point_name === 'Bust' && row.length === 40), true);
        assert.equal((await call('DELETE', `/api/measurement-points/${chest.json.point_id}`)).status, 409);
        assert.equal((await call('DELETE', `/api/measurement-points/${sleeve.json.point_id}`)).status, 200);

        const dropped = await call('PUT', `/api/transactions/tailor-work-orders/${orderId}`, {
            measurements: [{ point_id: chest.json.point_id, length: 41 }]
        });
        assert.equal(dropped.status, 400);
        const kept = await call('PUT', `/api/transactions/tailor-work-orders/${orderId}`, {
            measurements: [
                { point_id: chest.json.point_id, length: 41 },
                { point_id: waist.json.point_id, length: 32 }
            ]
        });
        assert.equal(kept.status, 200);
        assert.equal(kept.json.measurements.find((row) => row.point_id === chest.json.point_id).length, 41);

        const stockAfterMaterials = {
            current: (await call('GET', '/api/transactions/current-stock')).json.total,
            journals: (await call('GET', '/api/transactions/stock-journals')).json.total,
            issues: (await call('GET', '/api/transactions/stock-issue-requests')).json.total
        };
        assert.deepEqual(stockAfterMaterials, stockBefore);

        assert.equal((await call('POST', `/api/transactions/tailor-work-orders/${orderId}/status`, { status: 'Completed' })).status, 400);
        assert.equal((await call('GET', `/api/transactions/tailor-work-orders/${orderId}`)).json.status, 'Draft');
        assert.equal((await call('POST', `/api/transactions/tailor-work-orders/${orderId}/status`, { status: 'Started' })).json.status, 'Started');
        assert.equal((await call('POST', `/api/transactions/tailor-work-orders/${orderId}/status`, { status: 'Draft' })).status, 400);
        const editedMaterials = await call('PUT', `/api/transactions/tailor-work-orders/${orderId}`, {
            raw_materials: [{ item_id: cloth.itemId, uom_id: metre.uomId, quantity: 3 }]
        });
        assert.equal(editedMaterials.json.raw_materials[0].quantity, 3);
        assert.equal((await call('POST', `/api/transactions/tailor-work-orders/${orderId}/status`, { status: 'Completed' })).json.status, 'Completed');

        const salesId = createdOrder.json.sales_voucher_id;
        const purchaseId = createdOrder.json.purchase_voucher_id;
        const rewritten = await call('PUT', `/api/transactions/tailor-work-orders/${orderId}`, {
            customer_ledger_id: otherCustomerLedger.ledgerId,
            customer_price: 1800,
            stitching_rate: 300
        });
        assert.equal(rewritten.status, 200, JSON.stringify(rewritten.json));
        assert.equal(rewritten.json.sales_voucher_id, salesId);
        assert.equal(rewritten.json.purchase_voucher_id, purchaseId);
        assert.equal(rewritten.json.customer_ledger_id, otherCustomerLedger.ledgerId);
        assert.equal(rewritten.json.customer_price, 1800);
        assert.equal(rewritten.json.stitching_rate, 300);
        const rewrittenSales = await call('GET', `/api/transactions/sales-vouchers/${salesId}`);
        const rewrittenPurchase = await call('GET', `/api/transactions/purchase-vouchers/${purchaseId}`);
        assert.equal(rewrittenSales.json.voucherNo, `L${String(stamp).slice(-8)}-0002-S`);
        assert.equal(Number(rewrittenSales.json.totalAmount), 1800);
        assert.equal(Number(rewrittenSales.json.ledgerId), otherCustomerLedger.ledgerId);
        assert.equal(rewrittenPurchase.json.voucherNo, `L${String(stamp).slice(-8)}-0002-P`);
        assert.equal(Number(rewrittenPurchase.json.totalAmount), 300);
        assert.equal(Number(rewrittenPurchase.json.ledgerId), tailorLedger.ledgerId);

        const saleDate = rewrittenSales.json.voucherDate;
        const badCash = await call('POST', `/api/transactions/tailor-work-orders/${orderId}/advances`, {
            amount: 500,
            date: addDays(saleDate, 1),
            voucher_number: `R-${stamp}-1`,
            cash_ledger_id: otherCustomerLedger.ledgerId
        });
        assert.equal(badCash.status, 400);
        const advance = await call('POST', `/api/transactions/tailor-work-orders/${orderId}/advances`, {
            amount: 500,
            date: addDays(saleDate, 1),
            voucher_number: `R-${stamp}-1`,
            cash_ledger_id: cash.ledgerId
        });
        assert.equal(advance.status, 201, JSON.stringify(advance.json));
        assert.equal(advance.json.customer_amount_due, 1300);
        assert.equal(advance.json.receipt_voucher_ids.length, 1);
        const receiptId = advance.json.receipt_voucher_ids[0];
        tracked.receipts.push(receiptId);
        const receipt = await call('GET', `/api/transactions/receipt-vouchers/${receiptId}`);
        assert.equal(receipt.json.voucherNo, `R-${stamp}-1`);
        assert.equal(Number(receipt.json.totalAmount), 500);
        assert.equal(Number(receipt.json.ledgerId), otherCustomerLedger.ledgerId);
        const receiptLines = receipt.json.ledgerEntries;
        assert.equal(Number(receiptLines.find((line) => Number(line.ledgerId) === cash.ledgerId).debitAmount), 500);
        assert.equal(Number(receiptLines.find((line) => Number(line.ledgerId) === otherCustomerLedger.ledgerId).creditAmount), 500);

        const overAdvance = await call('POST', `/api/transactions/tailor-work-orders/${orderId}/advances`, {
            amount: 2000,
            date: addDays(saleDate, 2),
            voucher_number: `R-${stamp}-2`,
            cash_ledger_id: cash.ledgerId
        });
        assert.equal(overAdvance.json.customer_amount_due, -700);
        tracked.receipts.push(overAdvance.json.receipt_voucher_ids[1]);
        const payment = await call('POST', `/api/transactions/tailor-work-orders/${orderId}/payments`, {
            amount: 100,
            date: addDays(saleDate, 3),
            voucher_number: `P-${stamp}-1`,
            cash_ledger_id: cash.ledgerId
        });
        assert.equal(payment.status, 201, JSON.stringify(payment.json));
        assert.equal(payment.json.tailor_amount_due, 200);
        const paymentId = payment.json.payment_voucher_ids[0];
        tracked.payments.push(paymentId);
        const paymentVoucher = await call('GET', `/api/transactions/payment-vouchers/${paymentId}`);
        assert.equal(paymentVoucher.json.voucherNo, `P-${stamp}-1`);
        assert.equal(Number(paymentVoucher.json.ledgerId), tailorLedger.ledgerId);
        const paymentLines = paymentVoucher.json.ledgerEntries;
        assert.equal(Number(paymentLines.find((line) => Number(line.ledgerId) === tailorLedger.ledgerId).debitAmount), 100);
        assert.equal(Number(paymentLines.find((line) => Number(line.ledgerId) === cash.ledgerId).creditAmount), 100);
        const overPayment = await call('POST', `/api/transactions/tailor-work-orders/${orderId}/payments`, {
            amount: 400,
            date: addDays(saleDate, 4),
            voucher_number: `P-${stamp}-2`,
            cash_ledger_id: cash.ledgerId
        });
        assert.equal(overPayment.json.tailor_amount_due, -200);
        assert.deepEqual(overPayment.json.advances, [
            { voucher_no: `R-${stamp}-1`, date: addDays(saleDate, 1), amount: 500, is_cancelled: false },
            { voucher_no: `R-${stamp}-2`, date: addDays(saleDate, 2), amount: 2000, is_cancelled: false }
        ]);
        assert.deepEqual(overPayment.json.tailor_payments.map((row) => row.amount), [100, 400]);
        assert.equal(overPayment.json.payment_voucher_ids.length, 2);
        tracked.payments.push(overPayment.json.payment_voucher_ids[1]);

        const customerStatement = await call('GET', `/api/ledgers/${otherCustomerLedger.ledgerId}/statement`);
        assert.equal(customerStatement.status, 200);
        assert.deepEqual(customerStatement.json.lines.map((line) => line.voucher_type), ['sales', 'receipt', 'receipt']);
        assert.deepEqual(customerStatement.json.lines.map((line) => line.amount), [1800, 500, 2000]);
        assert.deepEqual(balances(customerStatement.json), [1800, 1300, -700]);
        const tailorStatement = await call('GET', `/api/ledgers/${tailorLedger.ledgerId}/statement`);
        assert.deepEqual(tailorStatement.json.lines.map((line) => line.voucher_type), ['purchase', 'payment', 'payment']);
        assert.deepEqual(tailorStatement.json.lines.map((line) => line.amount), [300, 100, 400]);
        assert.deepEqual(balances(tailorStatement.json), [-300, -200, 200]);
        const cashStatement = await call('GET', `/api/ledgers/${cash.ledgerId}/statement`);
        assert.deepEqual(cashStatement.json.lines.map((line) => line.voucher_type), ['receipt', 'receipt', 'payment', 'payment']);
        assert.deepEqual(balances(cashStatement.json), [500, 2500, 2400, 2000]);
        assert.equal(Number((await call('GET', `/api/ledgers/${otherCustomerLedger.ledgerId}`)).json.opening_balance_value), 0);
        assert.equal(Number((await call('GET', `/api/ledgers/${customerLedger.ledgerId}`)).json.opening_balance_value), 15);
        assert.equal(Number((await call('GET', `/api/ledgers/${tailorLedger.ledgerId}`)).json.opening_balance_value), 7);
        assert.equal(Number((await call('GET', `/api/ledgers/${cash.ledgerId}`)).json.opening_balance_value), 3);

        const pricedDown = await call('PUT', `/api/transactions/tailor-work-orders/${orderId}`, {
            customer_price: 100,
            stitching_rate: 20
        });
        assert.equal(pricedDown.json.customer_amount_due, -2400);
        assert.equal(pricedDown.json.tailor_amount_due, -480);
        assert.equal(pricedDown.json.sales_voucher_id, salesId);
        assert.equal(Number((await call('GET', `/api/transactions/sales-vouchers/${salesId}`)).json.totalAmount), 100);
        assert.equal(Number((await call('GET', `/api/transactions/purchase-vouchers/${purchaseId}`)).json.totalAmount), 20);
        const repricedStatement = await call('GET', `/api/ledgers/${otherCustomerLedger.ledgerId}/statement`);
        assert.deepEqual(repricedStatement.json.lines.map((line) => line.amount), [100, 500, 2000]);
        assert.deepEqual(balances(repricedStatement.json), [100, -400, -2400]);

        assert.equal((await call('DELETE', `/api/transactions/receipt-vouchers/${overAdvance.json.receipt_voucher_ids[1]}`)).status, 200);
        const afterVoid = await call('GET', `/api/transactions/tailor-work-orders/${orderId}`);
        assert.equal(afterVoid.json.customer_amount_due, -400);
        assert.equal(afterVoid.json.receipt_voucher_ids.length, 2);
        assert.deepEqual(afterVoid.json.advances.map((row) => row.is_cancelled), [false, true]);
        const voidedStatement = await call('GET', `/api/ledgers/${otherCustomerLedger.ledgerId}/statement`);
        assert.deepEqual(voidedStatement.json.lines.map((line) => line.amount), [100, 500]);
        assert.deepEqual(balances(voidedStatement.json), [100, -400]);

        const salesCountBeforeDelivery = (await call('GET', `/api/transactions/sales-vouchers?branchId=${branch.branchId}`)).json.total;
        const purchaseCountBeforeDelivery = (await call('GET', `/api/transactions/purchase-vouchers?branchId=${branch.branchId}`)).json.total;
        const delivered = await call('POST', `/api/transactions/tailor-work-orders/${orderId}/status`, { status: 'Delivered' });
        assert.equal(delivered.json.status, 'Delivered');
        assert.equal(delivered.json.sales_voucher_id, salesId);
        assert.equal(delivered.json.purchase_voucher_id, purchaseId);
        assert.equal((await call('GET', `/api/transactions/sales-vouchers?branchId=${branch.branchId}`)).json.total, salesCountBeforeDelivery);
        assert.equal((await call('GET', `/api/transactions/purchase-vouchers?branchId=${branch.branchId}`)).json.total, purchaseCountBeforeDelivery);
        assert.equal((await call('POST', `/api/transactions/tailor-work-orders/${orderId}/status`, { status: 'Cancelled' })).status, 400);
        assert.equal((await call('PUT', `/api/transactions/tailor-work-orders/${orderId}`, { customer_price: 90 })).status, 400);
        assert.equal((await call('PUT', `/api/transactions/tailor-work-orders/${orderId}`, {
            raw_materials: [],
            measurements: [
                { point_id: chest.json.point_id, length: 10 },
                { point_id: waist.json.point_id, length: 10 }
            ]
        })).status, 400);
        assert.equal((await call('GET', `/api/transactions/tailor-work-orders/${orderId}`)).json.customer_price, 100);
        const deliveredAdvance = await call('POST', `/api/transactions/tailor-work-orders/${orderId}/advances`, {
            amount: 10,
            date: addDays(saleDate, 5),
            voucher_number: `R-${stamp}-3`,
            cash_ledger_id: cash.ledgerId
        });
        assert.equal(deliveredAdvance.status, 201);
        tracked.receipts.push(deliveredAdvance.json.receipt_voucher_ids.at(-1));
        assert.equal(deliveredAdvance.json.customer_amount_due, -410);
        const deliveredPayment = await call('POST', `/api/transactions/tailor-work-orders/${orderId}/payments`, {
            amount: 5,
            date: addDays(saleDate, 6),
            voucher_number: `P-${stamp}-3`,
            cash_ledger_id: cash.ledgerId
        });
        assert.equal(deliveredPayment.json.tailor_amount_due, -485);
        const latePaymentId = deliveredPayment.json.payment_voucher_ids.at(-1);
        tracked.payments.push(latePaymentId);
        assert.equal((await call('DELETE', `/api/transactions/payment-vouchers/${latePaymentId}`)).status, 200);
        assert.equal((await call('GET', `/api/transactions/tailor-work-orders/${orderId}`)).json.tailor_amount_due, -480);

        const stockAtEnd = {
            current: (await call('GET', '/api/transactions/current-stock')).json.total,
            journals: (await call('GET', '/api/transactions/stock-journals')).json.total,
            issues: (await call('GET', '/api/transactions/stock-issue-requests')).json.total
        };
        assert.deepEqual(stockAtEnd, stockBefore);
        assert.equal((await call('GET', `/api/transactions/sales-vouchers?branchId=${branch.branchId}`)).json.total, salesBefore + 2);
        assert.equal((await call('GET', `/api/transactions/purchase-vouchers?branchId=${branch.branchId}`)).json.total, purchasesBefore + 2);

        const cancelAdvance = await call('POST', `/api/transactions/tailor-work-orders/${plainOrder.json.id}/advances`, {
            amount: 20,
            date: addDays(saleDate, 1),
            voucher_number: `R-${stamp}-plain`,
            cash_ledger_id: cash.ledgerId
        });
        assert.equal(cancelAdvance.json.customer_amount_due, 1980);
        const plainReceiptId = cancelAdvance.json.receipt_voucher_ids[0];
        tracked.receipts.push(plainReceiptId);
        assert.equal((await call('POST', `/api/transactions/tailor-work-orders/${plainOrder.json.id}/status`, { status: 'Started' })).json.status, 'Started');
        assert.equal((await call('POST', `/api/transactions/tailor-work-orders/${plainOrder.json.id}/status`, { status: 'Delivered' })).status, 400);
        const cancelled = await call('POST', `/api/transactions/tailor-work-orders/${plainOrder.json.id}/status`, { status: 'Cancelled' });
        assert.equal(cancelled.json.status, 'Cancelled');
        assert.equal(cancelled.json.customer_amount_due, 1980);
        const cancelledSales = await call('GET', `/api/transactions/sales-vouchers/${plainOrder.json.sales_voucher_id}`);
        const cancelledPurchase = await call('GET', `/api/transactions/purchase-vouchers/${plainOrder.json.purchase_voucher_id}`);
        const keptReceipt = await call('GET', `/api/transactions/receipt-vouchers/${plainReceiptId}`);
        assert.equal(cancelledSales.json.isCancelled === true || cancelledSales.json.isCancelled === 1, true);
        assert.equal(cancelledPurchase.json.isCancelled === true || cancelledPurchase.json.isCancelled === 1, true);
        assert.equal(keptReceipt.json.isCancelled === false || keptReceipt.json.isCancelled === 0, true);
        assert.equal((await call('POST', `/api/transactions/tailor-work-orders/${plainOrder.json.id}/advances`, {
            amount: 5,
            date: addDays(saleDate, 2),
            voucher_number: `R-${stamp}-no`,
            cash_ledger_id: cash.ledgerId
        })).status, 400);
        assert.equal((await call('POST', `/api/transactions/tailor-work-orders/${plainOrder.json.id}/payments`, {
            amount: 5,
            date: addDays(saleDate, 2),
            voucher_number: `P-${stamp}-no`,
            cash_ledger_id: cash.ledgerId
        })).status, 400);
        assert.equal((await call('PUT', `/api/transactions/tailor-work-orders/${plainOrder.json.id}`, { stitching_rate: 10 })).status, 400);
        assert.equal((await call('PUT', `/api/transactions/tailor-work-orders/${plainOrder.json.id}`, {
            raw_materials: [{ item_id: cloth.itemId, uom_id: metre.uomId, quantity: 1 }]
        })).status, 400);
        const plainStatement = await call('GET', `/api/ledgers/${customerLedger.ledgerId}/statement`);
        assert.equal(plainStatement.json.lines.some((line) => line.voucher_type === 'sales'), false);
        assert.equal(plainStatement.json.lines.some((line) => line.voucher_id === plainReceiptId), true);
    } finally {
        for (const destroy of created.reverse()) {
            try { await destroy(); } catch { /* leave the disposable database for the next run */ }
        }
        try { await user.destroy(); } catch { /* user may already be gone */ }
        await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        await models.sequelize.close();
    }
});
