'use strict';

const OPEN_FOR_DELIVERY = new Set(['Draft', 'Started', 'Completed']);

function money(value) {
    const number = Number(value);
    if (!Number.isFinite(number)) return 0;
    return Math.round(number * 100) / 100;
}

function quantity(value) {
    const number = Number(value);
    if (!Number.isFinite(number)) return 0;
    return Math.round(number * 10000) / 10000;
}

function day(value) {
    if (!value) return '';
    if (value instanceof Date) return value.toISOString().slice(0, 10);
    return String(value).slice(0, 10);
}

function inRange(date, from, to) {
    if (!from && !to) return true;
    if (!date) return false;
    if (from && date < from) return false;
    if (to && date > to) return false;
    return true;
}

function cancelled(order) {
    return order.status === 'Cancelled' || order.isCancelled === true || order.isCancelled === 1;
}

function orderFigures(order) {
    const advances = (order.receipts || [])
        .filter((row) => !row.isCancelled)
        .reduce((sum, row) => sum + Number(row.amount || 0), 0);
    const payments = (order.payments || [])
        .filter((row) => !row.isCancelled)
        .reduce((sum, row) => sum + Number(row.amount || 0), 0);
    const customerPrice = cancelled(order) ? 0 : money(order.customerPrice);
    const stitchingRate = cancelled(order) ? 0 : money(order.stitchingRate);
    return {
        customerPrice,
        stitchingRate,
        advances: money(advances),
        payments: money(payments),
        customerAmountDue: money(customerPrice - advances),
        tailorAmountDue: money(stitchingRate - payments)
    };
}

function byVoucherNo(left, right) {
    return String(left.voucher_no).localeCompare(String(right.voucher_no));
}

function datedOrders(orders, from, to) {
    return orders.filter((order) => inRange(order.salesDate, from, to));
}

function registerRow(order) {
    return {
        voucher_no: order.voucherNo,
        customer: order.customerName || '',
        tailor: order.tailorName || '',
        finished_item: order.finishedItemName || '',
        customer_price: money(order.customerPrice),
        stitching_rate: money(order.stitchingRate),
        expected_delivery: day(order.expectedDelivery),
        status: order.status
    };
}

function tailorWorkOrderRegister(orders, from, to) {
    const rows = datedOrders(orders, from, to).map(registerRow).sort(byVoucherNo);
    return table('tailor-work-orders', 'Tailor work order register', [
        ['voucher_no', 'Order'],
        ['customer', 'Customer'],
        ['tailor', 'Tailor'],
        ['finished_item', 'Finished item'],
        ['customer_price', 'Customer price'],
        ['stitching_rate', 'Stitching rate'],
        ['expected_delivery', 'Expected delivery'],
        ['status', 'Status']
    ], rows);
}

function deliveryDue(orders, asOf) {
    const rows = orders
        .filter((order) => OPEN_FOR_DELIVERY.has(order.status))
        .filter((order) => day(order.expectedDelivery) && day(order.expectedDelivery) <= asOf)
        .map((order) => {
            const row = registerRow(order);
            const due = Date.parse(`${asOf}T00:00:00Z`);
            const expected = Date.parse(`${row.expected_delivery}T00:00:00Z`);
            row.days_overdue = Math.round((due - expected) / 86400000);
            return row;
        })
        .sort((left, right) => left.expected_delivery.localeCompare(right.expected_delivery) || byVoucherNo(left, right));
    return table('delivery-due', 'Delivery due', [
        ['voucher_no', 'Order'],
        ['customer', 'Customer'],
        ['tailor', 'Tailor'],
        ['finished_item', 'Finished item'],
        ['expected_delivery', 'Expected delivery'],
        ['days_overdue', 'Days overdue'],
        ['status', 'Status']
    ], rows, [{ label: 'As of', value: asOf }, { label: 'Orders', value: rows.length }]);
}

function customerAmountDue(orders) {
    const rows = [];
    const groups = new Map();
    for (const order of orders) {
        const figures = orderFigures(order);
        if (figures.customerAmountDue === 0) continue;
        rows.push({
            voucher_no: order.voucherNo,
            customer: order.customerName || '',
            customer_price: figures.customerPrice,
            advances: figures.advances,
            customer_amount_due: figures.customerAmountDue
        });
        const key = order.customerName || `Customer ${order.customerContactId}`;
        groups.set(key, money((groups.get(key) || 0) + figures.customerAmountDue));
    }
    rows.sort(byVoucherNo);
    const summary = [...groups.entries()].map(([label, value]) => ({ label, value }));
    summary.push({
        label: 'Total',
        value: money(rows.reduce((sum, row) => sum + row.customer_amount_due, 0))
    });
    return table('customer-amount-due', 'Customer amount due', [
        ['voucher_no', 'Order'],
        ['customer', 'Customer'],
        ['customer_price', 'Customer price'],
        ['advances', 'Advances'],
        ['customer_amount_due', 'Customer amount due']
    ], rows, summary);
}

function tailorAmountDue(orders) {
    const rows = [];
    const groups = new Map();
    for (const order of orders) {
        const figures = orderFigures(order);
        if (figures.tailorAmountDue === 0) continue;
        rows.push({
            voucher_no: order.voucherNo,
            tailor: order.tailorName || '',
            stitching_rate: figures.stitchingRate,
            payments: figures.payments,
            tailor_amount_due: figures.tailorAmountDue
        });
        const key = order.tailorName || `Tailor ${order.tailorContactId}`;
        groups.set(key, money((groups.get(key) || 0) + figures.tailorAmountDue));
    }
    rows.sort(byVoucherNo);
    const summary = [...groups.entries()].map(([label, value]) => ({ label, value }));
    summary.push({
        label: 'Total',
        value: money(rows.reduce((sum, row) => sum + row.tailor_amount_due, 0))
    });
    return table('tailor-amount-due', 'Tailor amount due', [
        ['voucher_no', 'Order'],
        ['tailor', 'Tailor'],
        ['stitching_rate', 'Stitching rate'],
        ['payments', 'Payments'],
        ['tailor_amount_due', 'Tailor amount due']
    ], rows, summary);
}

function finishedItemSales(orders, from, to) {
    const groups = new Map();
    for (const order of datedOrders(orders, from, to)) {
        if (cancelled(order)) continue;
        const key = order.finishedItemId;
        const current = groups.get(key) || {
            finished_item: order.finishedItemName || '',
            orders: 0,
            customer_price: 0
        };
        current.orders += 1;
        current.customer_price = money(current.customer_price + Number(order.customerPrice));
        groups.set(key, current);
    }
    const rows = [...groups.values()].sort((left, right) => left.finished_item.localeCompare(right.finished_item));
    return table('finished-item-sales', 'Finished-item sales', [
        ['finished_item', 'Finished item'],
        ['orders', 'Orders'],
        ['customer_price', 'Customer price']
    ], rows, [{
        label: 'Total',
        value: money(rows.reduce((sum, row) => sum + row.customer_price, 0))
    }]);
}

function rawMaterialIssued(orders, from, to) {
    const rows = [];
    const groups = new Map();
    for (const order of datedOrders(orders, from, to)) {
        if (cancelled(order)) continue;
        for (const material of order.materials || []) {
            const qty = quantity(material.quantity);
            rows.push({
                voucher_no: order.voucherNo,
                item: material.itemName || '',
                uom: material.uomName || '',
                quantity: qty
            });
            const key = `${material.itemId}:${material.uomName || ''}`;
            const current = groups.get(key) || { label: material.itemName || `Item ${material.itemId}`, value: 0 };
            current.value = quantity(current.value + qty);
            groups.set(key, current);
        }
    }
    rows.sort((left, right) => String(left.item).localeCompare(String(right.item)) || byVoucherNo(left, right));
    return table('raw-material-issued', 'Raw material issued', [
        ['voucher_no', 'Order'],
        ['item', 'Raw material'],
        ['uom', 'Unit'],
        ['quantity', 'Quantity']
    ], rows, [...groups.values()]);
}

function stock(entries) {
    const groups = new Map();
    for (const entry of entries) {
        const key = `${entry.itemId}:${entry.godownId || 0}`;
        const current = groups.get(key) || {
            item: entry.itemName || '',
            godown: entry.godownName || '',
            quantity: 0
        };
        current.quantity = quantity(current.quantity + Number(entry.qtyIn || 0) - Number(entry.qtyOut || 0));
        groups.set(key, current);
    }
    const rows = [...groups.values()]
        .filter((row) => row.quantity !== 0)
        .sort((left, right) => left.item.localeCompare(right.item) || left.godown.localeCompare(right.godown));
    return table('stock', 'Stock', [
        ['item', 'Item'],
        ['godown', 'Godown'],
        ['quantity', 'Quantity']
    ], rows);
}

function signedOpening(ledger) {
    const value = money(ledger.openingBalanceValue);
    return ledger.openingBalanceType === 'Cr' ? -value : value;
}

function pushLine(rows, voucher, voucherType, debit, credit) {
    rows.push({
        voucher_date: day(voucher.voucherDate),
        voucher_type: voucherType,
        voucher_no: voucher.voucherNo,
        debit: money(debit),
        credit: money(credit)
    });
}

function linesForLedger(ledgerId, voucher, voucherType, headerIsCredit) {
    const own = (voucher.lines || []).filter((line) => Number(line.ledgerId) === Number(ledgerId));
    if (own.length > 0) {
        return [{
            debit: own.reduce((sum, line) => sum + Number(line.debit || 0), 0),
            credit: own.reduce((sum, line) => sum + Number(line.credit || 0), 0)
        }];
    }
    if (Number(voucher.ledgerId) !== Number(ledgerId)) return [];
    const amount = Number(voucher.totalAmount || 0);
    return [headerIsCredit ? { debit: 0, credit: amount } : { debit: amount, credit: 0 }];
}

function collectLedgerLines(ledgerId, books) {
    const rows = [];
    for (const voucher of books.sales || []) {
        if (voucher.isCancelled) continue;
        if (Number(voucher.ledgerId) !== Number(ledgerId)) continue;
        pushLine(rows, voucher, 'sales', voucher.totalAmount, 0);
    }
    for (const voucher of books.purchases || []) {
        if (voucher.isCancelled) continue;
        if (Number(voucher.ledgerId) !== Number(ledgerId)) continue;
        pushLine(rows, voucher, 'purchase', 0, voucher.totalAmount);
    }
    const paired = [
        ['receipts', 'receipt', true],
        ['payments', 'payment', false],
        ['journals', 'journal', false],
        ['contras', 'contra', false],
        ['creditNotes', 'credit_note', true],
        ['debitNotes', 'debit_note', false]
    ];
    for (const [key, voucherType, headerIsCredit] of paired) {
        for (const voucher of books[key] || []) {
            if (voucher.isCancelled) continue;
            for (const line of linesForLedger(ledgerId, voucher, voucherType, headerIsCredit)) {
                pushLine(rows, voucher, voucherType, line.debit, line.credit);
            }
        }
    }
    rows.sort((left, right) => left.voucher_date.localeCompare(right.voucher_date)
        || String(left.voucher_no).localeCompare(String(right.voucher_no))
        || left.voucher_type.localeCompare(right.voucher_type));
    return rows;
}

function ledgerStatement(ledger, books, from, to) {
    let opening = signedOpening(ledger);
    const period = [];
    for (const line of collectLedgerLines(ledger.ledgerId, books)) {
        if (to && line.voucher_date > to) continue;
        if (from && line.voucher_date < from) {
            opening = money(opening + line.debit - line.credit);
            continue;
        }
        period.push(line);
    }
    let running = opening;
    const rows = period.map((line) => {
        running = money(running + line.debit - line.credit);
        return { ...line, running_balance: running };
    });
    return table('ledger-statement', 'Ledger statement', [
        ['voucher_date', 'Date'],
        ['voucher_type', 'Type'],
        ['voucher_no', 'Voucher'],
        ['debit', 'Debit'],
        ['credit', 'Credit'],
        ['running_balance', 'Running balance']
    ], rows, [
        { label: ledger.ledgerName || `Ledger ${ledger.ledgerId}`, value: '' },
        { label: 'Opening balance', value: opening },
        { label: 'Closing balance', value: running }
    ]);
}

function cashOrBankBook(ledgers, books, kind, from, to) {
    const flag = kind === 'cash' ? 'isCashAccount' : 'isBankAccount';
    const selected = ledgers.filter((ledger) => ledger[flag] === true || ledger[flag] === 1);
    const rows = [];
    const summary = [];
    for (const ledger of selected) {
        const statement = ledgerStatement(ledger, books, from, to);
        const opening = statement.summary.find((item) => item.label === 'Opening balance').value;
        const closing = statement.summary.find((item) => item.label === 'Closing balance').value;
        summary.push({
            label: `${ledger.ledgerName || ledger.ledgerId} opening`,
            value: opening
        });
        summary.push({ label: `${ledger.ledgerName || ledger.ledgerId} closing`, value: closing });
        for (const line of statement.rows) {
            rows.push({ ledger: ledger.ledgerName || '', ...line });
        }
    }
    const title = kind === 'cash' ? 'Cash book' : 'Bank book';
    const id = kind === 'cash' ? 'cash-book' : 'bank-book';
    return table(id, title, [
        ['ledger', 'Ledger'],
        ['voucher_date', 'Date'],
        ['voucher_type', 'Type'],
        ['voucher_no', 'Voucher'],
        ['debit', 'Debit'],
        ['credit', 'Credit'],
        ['running_balance', 'Running balance']
    ], rows, summary);
}

function dayBook(vouchers, from, to) {
    const rows = vouchers
        .filter((voucher) => !voucher.isCancelled)
        .map((voucher) => ({
            voucher_date: day(voucher.voucherDate),
            voucher_type: voucher.voucherType,
            voucher_no: voucher.voucherNo,
            party: voucher.partyName || '',
            amount: money(voucher.totalAmount)
        }))
        .filter((row) => inRange(row.voucher_date, from, to))
        .sort((left, right) => left.voucher_date.localeCompare(right.voucher_date)
            || left.voucher_type.localeCompare(right.voucher_type)
            || String(left.voucher_no).localeCompare(String(right.voucher_no)));
    return table('day-book', 'Day book', [
        ['voucher_date', 'Date'],
        ['voucher_type', 'Type'],
        ['voucher_no', 'Voucher'],
        ['party', 'Party'],
        ['amount', 'Amount']
    ], rows, [{
        label: 'Total',
        value: money(rows.reduce((sum, row) => sum + row.amount, 0))
    }]);
}

function billWiseOutstanding(orders, records) {
    const rows = [];
    for (const order of orders) {
        const figures = orderFigures(order);
        if (figures.customerAmountDue !== 0) {
            rows.push({
                party: order.customerName || '',
                role: 'customer',
                bill: order.voucherNo,
                bill_amount: figures.customerPrice,
                settled: figures.advances,
                outstanding: figures.customerAmountDue,
                due_date: day(order.expectedDelivery),
                source: 'tailor_work_order'
            });
        }
        if (figures.tailorAmountDue !== 0) {
            rows.push({
                party: order.tailorName || '',
                role: 'tailor',
                bill: order.voucherNo,
                bill_amount: figures.stitchingRate,
                settled: figures.payments,
                outstanding: figures.tailorAmountDue,
                due_date: day(order.expectedDelivery),
                source: 'tailor_work_order'
            });
        }
    }
    for (const record of records || []) {
        const amount = money(record.amount);
        if (amount === 0) continue;
        rows.push({
            party: record.partyName || '',
            role: '',
            bill: record.refVoucherNo || '',
            bill_amount: amount,
            settled: 0,
            outstanding: amount,
            due_date: day(record.dueDate),
            source: 'bill_wise_record'
        });
    }
    rows.sort((left, right) => String(left.party).localeCompare(String(right.party)) || String(left.bill).localeCompare(String(right.bill)));
    return table('bill-wise-outstanding', 'Bill-wise outstanding', [
        ['party', 'Party'],
        ['role', 'Role'],
        ['bill', 'Bill'],
        ['bill_amount', 'Bill amount'],
        ['settled', 'Settled'],
        ['outstanding', 'Outstanding'],
        ['due_date', 'Due date'],
        ['source', 'Source']
    ], rows, [{
        label: 'Outstanding',
        value: money(rows.reduce((sum, row) => sum + row.outstanding, 0))
    }]);
}

function table(id, title, columns, rows, summary) {
    return {
        id,
        title,
        summary: summary || [],
        columns: columns.map(([key, label]) => ({ key, label })),
        rows
    };
}

module.exports = {
    money,
    day,
    orderFigures,
    tailorWorkOrderRegister,
    deliveryDue,
    customerAmountDue,
    tailorAmountDue,
    finishedItemSales,
    rawMaterialIssued,
    stock,
    ledgerStatement,
    cashOrBankBook,
    dayBook,
    billWiseOutstanding
};
