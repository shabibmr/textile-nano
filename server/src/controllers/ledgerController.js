const { fromSchemaBody, schemaJson } = require('./genericController');

function presentLedger(ledger) {
    return schemaJson(ledger, 'both');
}
const { Ledger, AccountGroup, Contact } = require('../models');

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
