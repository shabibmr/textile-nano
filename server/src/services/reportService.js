'use strict';

const { Op } = require('sequelize');
const {
    TailorWorkOrder,
    TailorWorkOrderMaterial,
    TailorWorkOrderReceipt,
    TailorWorkOrderPayment,
    Contact,
    Item,
    Uom,
    Godown,
    Ledger,
    StockLedger,
    BillWiseRecord,
    Voucher,
    SalesVoucherMain,
    PurchaseVoucherMain,
    ReceiptVoucherMain,
    ReceiptVoucherLineLedgers,
    PaymentVoucherMain,
    PaymentVoucherLineLedgers,
    JournalRegisterMain,
    JournalRegisterLineLedgers,
    ContraVoucherMain,
    ContraVoucherLineLedgers,
    CreditNoteMain,
    CreditNoteLineLedgers,
    DebitNoteMain,
    DebitNoteLineLedgers
} = require('../models');
const shape = require('./reportShape');

const DATE = /^\d{4}-\d{2}-\d{2}$/;

function fail(status, message) {
    const error = new Error(message);
    error.status = status;
    return error;
}

function optionalDate(query, key) {
    const value = query[key];
    if (value === undefined || value === null || value === '') return null;
    if (!DATE.test(String(value))) throw fail(400, `${key} must be YYYY-MM-DD.`);
    return String(value);
}

function today() {
    return new Date().toISOString().slice(0, 10);
}

function flag(value) {
    return value === true || value === 1;
}

function indexBy(rows, key) {
    const map = new Map();
    for (const row of rows) map.set(row[key], row);
    return map;
}

function plainVoucher(voucher, lines) {
    return {
        id: voucher.id,
        voucherNo: voucher.voucherNo,
        voucherDate: voucher.voucherDate,
        totalAmount: voucher.totalAmount,
        isCancelled: flag(voucher.isCancelled),
        ledgerId: voucher.ledgerId,
        contactId: voucher.contactId,
        narration: voucher.narration,
        lines
    };
}

async function linesByMain(LineModel) {
    const lines = await LineModel.findAll();
    const grouped = new Map();
    for (const line of lines) {
        const list = grouped.get(line.mainId) || [];
        list.push({
            ledgerId: line.ledgerId,
            debit: line.debitAmount,
            credit: line.creditAmount
        });
        grouped.set(line.mainId, list);
    }
    return grouped;
}

async function loadVouchers(MainModel, LineModel) {
    const [mains, lines] = await Promise.all([
        MainModel.findAll(),
        LineModel ? linesByMain(LineModel) : Promise.resolve(new Map())
    ]);
    return mains.map((voucher) => plainVoucher(voucher, lines.get(voucher.id) || []));
}

async function loadBooks() {
    const [sales, purchases, receipts, payments, journals, contras, creditNotes, debitNotes] = await Promise.all([
        loadVouchers(SalesVoucherMain, null),
        loadVouchers(PurchaseVoucherMain, null),
        loadVouchers(ReceiptVoucherMain, ReceiptVoucherLineLedgers),
        loadVouchers(PaymentVoucherMain, PaymentVoucherLineLedgers),
        loadVouchers(JournalRegisterMain, JournalRegisterLineLedgers),
        loadVouchers(ContraVoucherMain, ContraVoucherLineLedgers),
        loadVouchers(CreditNoteMain, CreditNoteLineLedgers),
        loadVouchers(DebitNoteMain, DebitNoteLineLedgers)
    ]);
    return { sales, purchases, receipts, payments, journals, contras, creditNotes, debitNotes };
}

async function loadOrders() {
    const [orders, contacts, items, uoms, materials, receiptLinks, paymentLinks, sales] = await Promise.all([
        TailorWorkOrder.findAll(),
        Contact.findAll(),
        Item.findAll(),
        Uom.findAll(),
        TailorWorkOrderMaterial.findAll(),
        TailorWorkOrderReceipt.findAll({ include: [{ model: ReceiptVoucherMain, as: 'receipt' }] }),
        TailorWorkOrderPayment.findAll({ include: [{ model: PaymentVoucherMain, as: 'payment' }] }),
        SalesVoucherMain.findAll()
    ]);
    const contactById = indexBy(contacts, 'contactId');
    const itemById = indexBy(items, 'itemId');
    const uomById = indexBy(uoms, 'uomId');
    const salesById = indexBy(sales, 'id');
    const materialsByOrder = new Map();
    for (const material of materials) {
        const list = materialsByOrder.get(material.orderId) || [];
        const item = itemById.get(material.itemId);
        const uom = uomById.get(material.uomId);
        list.push({
            itemId: material.itemId,
            itemName: item ? item.itemName : '',
            uomName: uom ? uom.uomName : '',
            quantity: material.quantity
        });
        materialsByOrder.set(material.orderId, list);
    }
    const receiptsByOrder = new Map();
    for (const link of receiptLinks) {
        const list = receiptsByOrder.get(link.orderId) || [];
        if (link.receipt) {
            list.push({ amount: link.receipt.totalAmount, isCancelled: flag(link.receipt.isCancelled) });
        }
        receiptsByOrder.set(link.orderId, list);
    }
    const paymentsByOrder = new Map();
    for (const link of paymentLinks) {
        const list = paymentsByOrder.get(link.orderId) || [];
        if (link.payment) {
            list.push({ amount: link.payment.totalAmount, isCancelled: flag(link.payment.isCancelled) });
        }
        paymentsByOrder.set(link.orderId, list);
    }
    return orders.map((order) => {
        const sale = salesById.get(order.salesVoucherId);
        const customer = contactById.get(order.customerContactId);
        const tailor = contactById.get(order.tailorContactId);
        const item = itemById.get(order.finishedItemId);
        return {
            voucherNo: order.voucherNo,
            status: order.status,
            isCancelled: flag(order.isCancelled),
            customerContactId: order.customerContactId,
            tailorContactId: order.tailorContactId,
            customerName: customer ? customer.contactName : '',
            tailorName: tailor ? tailor.contactName : '',
            finishedItemId: order.finishedItemId,
            finishedItemName: item ? item.itemName : '',
            customerPrice: order.customerPrice,
            stitchingRate: order.stitchingRate,
            expectedDelivery: order.expectedDelivery,
            salesDate: sale ? shape.day(sale.voucherDate) : '',
            materials: materialsByOrder.get(order.id) || [],
            receipts: receiptsByOrder.get(order.id) || [],
            payments: paymentsByOrder.get(order.id) || []
        };
    });
}

async function loadStock(asOf) {
    const [entries, items, godowns] = await Promise.all([
        StockLedger.findAll({
            where: {
                [Op.or]: [
                    { transactionDate: { [Op.lte]: asOf } },
                    { transactionDate: null }
                ]
            }
        }),
        Item.findAll(),
        Godown.findAll()
    ]);
    const itemById = indexBy(items, 'itemId');
    const godownById = indexBy(godowns, 'godownId');
    const rows = entries.map((entry) => {
        const item = itemById.get(entry.itemId);
        const godown = godownById.get(entry.godownId);
        return {
            itemId: entry.itemId,
            itemName: item ? item.itemName : '',
            godownId: entry.godownId,
            godownName: godown ? godown.godownName : '',
            qtyIn: entry.qtyIn,
            qtyOut: entry.qtyOut
        };
    });
    for (const item of items) {
        const opening = Number(item.openingBalanceQuantity || 0);
        if (!opening) continue;
        rows.push({
            itemId: item.itemId,
            itemName: item.itemName,
            godownId: null,
            godownName: '',
            qtyIn: opening,
            qtyOut: 0
        });
    }
    return rows;
}

async function loadLedgers() {
    const ledgers = await Ledger.findAll();
    return ledgers.map((ledger) => ({
        ledgerId: ledger.ledgerId,
        ledgerName: ledger.ledgerName,
        openingBalanceValue: ledger.openingBalanceValue,
        openingBalanceType: ledger.openingBalanceType,
        isCashAccount: ledger.isCashAccount,
        isBankAccount: ledger.isBankAccount
    }));
}

async function loadBillRecords() {
    const records = await BillWiseRecord.findAll({
        include: [{ model: Voucher, as: 'voucher', include: [{ model: Ledger, as: 'ledger' }] }]
    });
    return records.map((record) => ({
        refVoucherNo: record.refVoucherNo,
        amount: record.amount,
        dueDate: record.dueDate,
        partyName: record.voucher && record.voucher.ledger ? record.voucher.ledger.ledgerName : ''
    }));
}

function partyName(voucher, contacts) {
    const contact = contacts.get(voucher.contactId);
    return contact ? contact.contactName : '';
}

async function loadDayBookVouchers() {
    const [books, contacts] = await Promise.all([loadBooks(), Contact.findAll()]);
    const contactById = indexBy(contacts, 'contactId');
    const kinds = [
        ['sales', 'sales'],
        ['purchases', 'purchase'],
        ['receipts', 'receipt'],
        ['payments', 'payment'],
        ['journals', 'journal'],
        ['contras', 'contra'],
        ['creditNotes', 'credit_note'],
        ['debitNotes', 'debit_note']
    ];
    const vouchers = [];
    for (const [key, voucherType] of kinds) {
        for (const voucher of books[key]) {
            vouchers.push({
                ...voucher,
                voucherType,
                partyName: partyName(voucher, contactById)
            });
        }
    }
    return vouchers;
}

const BUILDERS = {
    'tailor-work-orders': async (query) => shape.tailorWorkOrderRegister(
        await loadOrders(),
        optionalDate(query, 'from'),
        optionalDate(query, 'to')
    ),
    'delivery-due': async (query) => shape.deliveryDue(
        await loadOrders(),
        optionalDate(query, 'as_of') || today()
    ),
    'customer-amount-due': async () => shape.customerAmountDue(await loadOrders()),
    'tailor-amount-due': async () => shape.tailorAmountDue(await loadOrders()),
    'finished-item-sales': async (query) => shape.finishedItemSales(
        await loadOrders(),
        optionalDate(query, 'from'),
        optionalDate(query, 'to')
    ),
    'raw-material-issued': async (query) => shape.rawMaterialIssued(
        await loadOrders(),
        optionalDate(query, 'from'),
        optionalDate(query, 'to')
    ),
    stock: async (query) => shape.stock(await loadStock(optionalDate(query, 'as_of') || today())),
    'ledger-statement': async (query) => {
        const ledgerId = Number(query.ledger_id);
        if (!Number.isInteger(ledgerId) || ledgerId <= 0) throw fail(400, 'ledger_id is required.');
        const ledgers = await loadLedgers();
        const ledger = ledgers.find((row) => Number(row.ledgerId) === ledgerId);
        if (!ledger) throw fail(404, 'Ledger not found');
        return shape.ledgerStatement(
            ledger,
            await loadBooks(),
            optionalDate(query, 'from'),
            optionalDate(query, 'to')
        );
    },
    'cash-book': async (query) => shape.cashOrBankBook(
        await loadLedgers(),
        await loadBooks(),
        'cash',
        optionalDate(query, 'from'),
        optionalDate(query, 'to')
    ),
    'bank-book': async (query) => shape.cashOrBankBook(
        await loadLedgers(),
        await loadBooks(),
        'bank',
        optionalDate(query, 'from'),
        optionalDate(query, 'to')
    ),
    'day-book': async (query) => {
        let from = optionalDate(query, 'from');
        let to = optionalDate(query, 'to');
        if (!from && !to) {
            from = today();
            to = from;
        }
        return shape.dayBook(await loadDayBookVouchers(), from, to);
    },
    'bill-wise-outstanding': async () => shape.billWiseOutstanding(await loadOrders(), await loadBillRecords())
};

async function build(name, query) {
    const builder = BUILDERS[name];
    if (!builder) throw fail(404, 'Report not found');
    return builder(query || {});
}

module.exports = { build, BUILDERS };
