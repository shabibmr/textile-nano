const { fromSchemaBody, schemaJson } = require('./genericController');

function presentLedger(ledger) {
    return schemaJson(ledger, 'both');
}
const {
    Ledger,
    AccountGroup,
    Contact,
    SalesVoucherMain,
    PurchaseVoucherMain,
    ReceiptVoucherMain,
    ReceiptVoucherLineLedgers,
    PaymentVoucherMain,
    PaymentVoucherLineLedgers
} = require('../models');

exports.create = async (req, res) => {
    try {
        const ledger = await Ledger.create(fromSchemaBody(Ledger, req.body));
        res.status(201).send(presentLedger(ledger));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const ledgers = await Ledger.findAll({
            include: [
                { model: AccountGroup, as: 'group' },
                { model: Contact, as: 'contact' }
            ]
        });
        res.send(ledgers.map(presentLedger));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const ledger = await Ledger.findByPk(req.params.id, {
            include: [
                { model: AccountGroup, as: 'group' },
                { model: Contact, as: 'contact' }
            ]
        });
        if (!ledger) return res.status(404).send({ error: 'Ledger not found' });
        res.send(presentLedger(ledger));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const ledger = await Ledger.findByPk(req.params.id);
        if (!ledger) return res.status(404).send({ error: 'Ledger not found' });

        await ledger.update(fromSchemaBody(Ledger, req.body));
        res.send(presentLedger(ledger));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const deleted = await Ledger.destroy({
            where: { ledgerId: req.params.id }
        });
        if (!deleted) return res.status(404).send({ error: 'Ledger not found' });
        res.send({ message: 'Ledger deleted successfully' });
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findByGroup = async (req, res) => {
    try {
        const ledgers = await Ledger.findAll({
            where: { groupId: req.params.groupId }
        });
        res.send(ledgers.map(presentLedger));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findBankAccounts = async (req, res) => {
    try {
        const ledgers = await Ledger.findAll({
            where: { isBankAccount: true }
        });
        res.send(ledgers.map(presentLedger));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

function statementDay(value) {
    if (!value) return '';
    if (value instanceof Date) return value.toISOString().slice(0, 10);
    return String(value).slice(0, 10);
}

function addStatementRow(rows, voucher, voucherType, debit, credit) {
    const key = `${voucherType}:${voucher.id}`;
    const existing = rows.get(key);
    if (existing) {
        existing.debit += Number(debit) || 0;
        existing.credit += Number(credit) || 0;
        return;
    }
    rows.set(key, {
        voucher_type: voucherType,
        voucher_id: voucher.id,
        voucher_no: voucher.voucherNo,
        voucher_date: statementDay(voucher.voucherDate),
        amount: Number(voucher.totalAmount),
        debit: Number(debit) || 0,
        credit: Number(credit) || 0
    });
}

exports.statement = async (req, res) => {
    try {
        const ledger = await Ledger.findByPk(req.params.id);
        if (!ledger) return res.status(404).send({ error: 'Ledger not found' });

        const rows = new Map();
        const sales = await SalesVoucherMain.findAll({
            where: { ledgerId: ledger.ledgerId, isCancelled: false }
        });
        for (const voucher of sales) {
            addStatementRow(rows, voucher, 'sales', voucher.totalAmount, 0);
        }
        const purchases = await PurchaseVoucherMain.findAll({
            where: { ledgerId: ledger.ledgerId, isCancelled: false }
        });
        for (const voucher of purchases) {
            addStatementRow(rows, voucher, 'purchase', 0, voucher.totalAmount);
        }

        async function addFromLines(LineModel, MainModel, voucherType, headerCredit) {
            const lines = await LineModel.findAll({ where: { ledgerId: ledger.ledgerId } });
            const ids = [...new Set(lines.map((line) => line.mainId))];
            const mains = ids.length
                ? await MainModel.findAll({ where: { id: ids, isCancelled: false } })
                : [];
            const open = new Map(mains.map((voucher) => [voucher.id, voucher]));
            const seen = new Set();
            for (const line of lines) {
                const voucher = open.get(line.mainId);
                if (!voucher) continue;
                seen.add(voucher.id);
                addStatementRow(rows, voucher, voucherType, line.debitAmount, line.creditAmount);
            }
            const headers = await MainModel.findAll({
                where: { ledgerId: ledger.ledgerId, isCancelled: false }
            });
            for (const voucher of headers) {
                if (seen.has(voucher.id)) continue;
                if (headerCredit) addStatementRow(rows, voucher, voucherType, 0, voucher.totalAmount);
                else addStatementRow(rows, voucher, voucherType, voucher.totalAmount, 0);
            }
        }

        await addFromLines(ReceiptVoucherLineLedgers, ReceiptVoucherMain, 'receipt', true);
        await addFromLines(PaymentVoucherLineLedgers, PaymentVoucherMain, 'payment', false);

        const lines = [...rows.values()].sort((left, right) => {
            const byDate = left.voucher_date.localeCompare(right.voucher_date);
            if (byDate !== 0) return byDate;
            return String(left.voucher_no).localeCompare(String(right.voucher_no));
        });
        let running = 0;
        const presented = lines.map((line) => {
            running = Math.round((running + line.debit - line.credit) * 100) / 100;
            return {
                voucher_type: line.voucher_type,
                voucher_id: line.voucher_id,
                voucher_no: line.voucher_no,
                voucher_date: line.voucher_date,
                amount: Math.round(line.amount * 100) / 100,
                running_balance: running
            };
        });
        res.send({ ledger_id: ledger.ledgerId, lines: presented });
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findCashAccounts = async (req, res) => {
    try {
        const ledgers = await Ledger.findAll({
            where: { isCashAccount: true }
        });
        res.send(ledgers.map(presentLedger));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
