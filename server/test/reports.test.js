'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const shape = require('../src/services/reportShape');

function order(overrides) {
    return {
        voucherNo: 'TW-1',
        status: 'Started',
        isCancelled: false,
        customerContactId: 1,
        tailorContactId: 2,
        customerName: 'Asha',
        tailorName: 'Ravi',
        finishedItemId: 9,
        finishedItemName: 'Shirt',
        customerPrice: 1000,
        stitchingRate: 300,
        expectedDelivery: '2026-04-01',
        salesDate: '2026-03-01',
        materials: [],
        receipts: [],
        payments: [],
        ...overrides
    };
}

test('customer amount due keeps a negative balance after a cancelled order', () => {
    const report = shape.customerAmountDue([
        order({
            status: 'Cancelled',
            isCancelled: true,
            receipts: [{ amount: 200, isCancelled: false }]
        }),
        order({
            voucherNo: 'TW-2',
            receipts: [{ amount: 400, isCancelled: false }, { amount: 50, isCancelled: true }]
        })
    ]);
    assert.deepEqual(report.rows.map((row) => [row.voucher_no, row.customer_amount_due]), [
        ['TW-1', -200],
        ['TW-2', 600]
    ]);
    assert.equal(report.summary.find((item) => item.label === 'Asha').value, 400);
});

test('tailor amount due subtracts payments and groups by tailor', () => {
    const report = shape.tailorAmountDue([
        order({ payments: [{ amount: 100, isCancelled: false }] }),
        order({ voucherNo: 'TW-2', tailorName: 'Ravi', payments: [] })
    ]);
    assert.equal(report.rows[0].tailor_amount_due, 200);
    assert.equal(report.rows[1].tailor_amount_due, 300);
    assert.equal(report.summary.find((item) => item.label === 'Total').value, 500);
});

test('delivery due lists open orders on or before the as-of date', () => {
    const report = shape.deliveryDue([
        order({ expectedDelivery: '2026-04-01', status: 'Completed' }),
        order({ voucherNo: 'TW-2', expectedDelivery: '2026-04-03', status: 'Started' }),
        order({ voucherNo: 'TW-3', expectedDelivery: '2026-03-01', status: 'Delivered' }),
        order({ voucherNo: 'TW-4', expectedDelivery: '2026-03-01', status: 'Cancelled' })
    ], '2026-04-02');
    assert.deepEqual(report.rows.map((row) => row.voucher_no), ['TW-1']);
    assert.equal(report.rows[0].days_overdue, 1);
});

test('finished-item sales and raw material follow the sales date and skip cancelled orders', () => {
    const late = order({
        voucherNo: 'TW-2',
        salesDate: '2026-05-01',
        finishedItemName: 'Shirt',
        customerPrice: 50
    });
    const cancelledOrder = order({
        voucherNo: 'TW-3',
        status: 'Cancelled',
        isCancelled: true,
        customerPrice: 999,
        materials: [{ itemId: 3, itemName: 'Cloth', uomName: 'm', quantity: 9 }]
    });
    const open = order({
        materials: [{ itemId: 3, itemName: 'Cloth', uomName: 'm', quantity: 2.5 }]
    });
    const sales = shape.finishedItemSales([open, late, cancelledOrder], '2026-03-01', '2026-03-31');
    assert.equal(sales.rows.length, 1);
    assert.equal(sales.rows[0].customer_price, 1000);
    assert.equal(sales.rows[0].orders, 1);
    const cloth = shape.rawMaterialIssued([open, cancelledOrder], null, null);
    assert.equal(cloth.rows.length, 1);
    assert.equal(cloth.rows[0].quantity, 2.5);
    assert.equal(cloth.summary[0].value, 2.5);
});

test('stock nets quantity in and out by item and godown', () => {
    const report = shape.stock([
        { itemId: 1, itemName: 'Cloth', godownId: 4, godownName: 'Main', qtyIn: 10, qtyOut: 3 },
        { itemId: 1, itemName: 'Cloth', godownId: 4, godownName: 'Main', qtyIn: 0, qtyOut: 7 },
        { itemId: 1, itemName: 'Cloth', godownId: 5, godownName: 'Shop', qtyIn: 1, qtyOut: 1 }
    ]);
    assert.equal(report.rows.length, 0);
    const kept = shape.stock([
        { itemId: 1, itemName: 'Cloth', godownId: 4, godownName: 'Main', qtyIn: 10, qtyOut: 4 }
    ]);
    assert.equal(kept.rows[0].quantity, 6);
});

test('ledger statement runs a balance from the opening and does not double a sales header', () => {
    const ledger = {
        ledgerId: 7,
        ledgerName: 'Asha',
        openingBalanceValue: 100,
        openingBalanceType: 'Dr'
    };
    const books = {
        sales: [{
            id: 1,
            ledgerId: 7,
            voucherNo: 'S-1',
            voucherDate: '2026-03-02',
            totalAmount: 1000,
            isCancelled: false,
            lines: [{ ledgerId: 7, debit: 1000, credit: 0 }]
        }],
        purchases: [],
        receipts: [{
            id: 2,
            ledgerId: 7,
            voucherNo: 'R-1',
            voucherDate: '2026-03-03',
            totalAmount: 400,
            isCancelled: false,
            lines: [
                { ledgerId: 8, debit: 400, credit: 0 },
                { ledgerId: 7, debit: 0, credit: 400 }
            ]
        }],
        payments: [],
        journals: [{
            id: 3,
            ledgerId: null,
            voucherNo: 'J-1',
            voucherDate: '2026-02-01',
            totalAmount: 25,
            isCancelled: false,
            lines: [{ ledgerId: 7, debit: 25, credit: 0 }]
        }],
        contras: [],
        creditNotes: [],
        debitNotes: []
    };
    const report = shape.ledgerStatement(ledger, books, '2026-03-01', '2026-03-31');
    assert.equal(report.summary.find((item) => item.label === 'Opening balance').value, 125);
    assert.deepEqual(report.rows.map((row) => [row.voucher_no, row.running_balance]), [
        ['S-1', 1125],
        ['R-1', 725]
    ]);
});

test('cash book keeps cash lines and a credit opening', () => {
    const ledgers = [
        { ledgerId: 8, ledgerName: 'Cash', openingBalanceValue: 50, openingBalanceType: 'Cr', isCashAccount: true },
        { ledgerId: 9, ledgerName: 'Bank', openingBalanceValue: 10, openingBalanceType: 'Dr', isBankAccount: true }
    ];
    const books = {
        sales: [],
        purchases: [],
        receipts: [{
            id: 2,
            ledgerId: 7,
            voucherNo: 'R-1',
            voucherDate: '2026-03-03',
            totalAmount: 400,
            isCancelled: false,
            lines: [{ ledgerId: 8, debit: 400, credit: 0 }]
        }],
        payments: [],
        journals: [],
        contras: [{
            id: 4,
            voucherNo: 'C-1',
            voucherDate: '2026-03-04',
            totalAmount: 40,
            isCancelled: false,
            lines: [{ ledgerId: 9, debit: 40, credit: 0 }]
        }],
        creditNotes: [],
        debitNotes: []
    };
    const cash = shape.cashOrBankBook(ledgers, books, 'cash', null, null);
    assert.equal(cash.rows.length, 1);
    assert.equal(cash.rows[0].ledger, 'Cash');
    assert.equal(cash.rows[0].running_balance, 350);
    const bank = shape.cashOrBankBook(ledgers, books, 'bank', null, null);
    assert.equal(bank.rows[0].voucher_no, 'C-1');
    assert.equal(bank.rows[0].running_balance, 50);
});

test('day book skips cancelled vouchers and sums the day', () => {
    const report = shape.dayBook([
        { voucherDate: '2026-03-01', voucherType: 'sales', voucherNo: 'S-1', partyName: 'Asha', totalAmount: 1000, isCancelled: false },
        { voucherDate: '2026-03-01', voucherType: 'sales', voucherNo: 'S-2', partyName: 'Asha', totalAmount: 5, isCancelled: true },
        { voucherDate: '2026-03-02', voucherType: 'receipt', voucherNo: 'R-1', partyName: 'Asha', totalAmount: 10, isCancelled: false }
    ], '2026-03-01', '2026-03-01');
    assert.equal(report.rows.length, 1);
    assert.equal(report.summary[0].value, 1000);
});

test('bill-wise outstanding keeps open tailor bills and bill-wise records', () => {
    const report = shape.billWiseOutstanding([
        order({ receipts: [{ amount: 1000, isCancelled: false }], payments: [{ amount: 300, isCancelled: false }] })
    ], [
        { refVoucherNo: 'OLD-1', amount: 15, dueDate: '2026-01-01', partyName: 'Old bill' },
        { refVoucherNo: 'ZERO', amount: 0, dueDate: '2026-01-01', partyName: 'Settled' }
    ]);
    assert.equal(report.rows.length, 1);
    assert.equal(report.rows[0].source, 'bill_wise_record');
    assert.equal(report.rows[0].outstanding, 15);
});
