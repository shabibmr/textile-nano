const { sequelize, Contact, Ledger } = require('../models');
const { ensurePartyLedger } = require('../services/partyLedger');
const { fromSchemaBody, schemaJson } = require('./genericController');

exports.create = async (req, res) => {
    try {
        const contact = await sequelize.transaction(async (transaction) => {
            const saved = await Contact.create(fromSchemaBody(Contact, req.body), { transaction });
            await ensurePartyLedger(saved, transaction);
            return saved;
        });
        res.status(201).send(schemaJson(contact));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const { contactType } = req.query;
        const where = {};
        if (contactType) where.contactType = contactType;

        const contacts = await Contact.findAll({ where });
        res.send(contacts.map(schemaJson));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const contact = await Contact.findByPk(req.params.id);
        if (!contact) return res.status(404).send({ error: 'Contact not found' });
        res.send(schemaJson(contact));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const contact = await Contact.findByPk(req.params.id);
        if (!contact) return res.status(404).send({ error: 'Contact not found' });

        await contact.update(fromSchemaBody(Contact, req.body));
        res.send(schemaJson(contact));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const contactId = req.params.id;
        const deleted = await sequelize.transaction(async (transaction) => {
            // Takes the contact's unused ledger with it. The database refuses
            // one that a voucher points at, and the whole delete rolls back.
            await Ledger.destroy({ where: { contactId, openingBalanceValue: 0 }, transaction });
            return Contact.destroy({ where: { contactId }, transaction });
        });
        if (!deleted) return res.status(404).send({ error: 'Contact not found' });
        res.send({ message: 'Contact deleted successfully' });
    } catch (error) {
        if (error.name === 'SequelizeForeignKeyConstraintError') {
            return res.status(409).send({ error: 'A contact with vouchers or an opening balance cannot be deleted.' });
        }
        res.status(500).send({ error: error.message });
    }
};

exports.findCustomers = async (req, res) => {
    try {
        const contacts = await Contact.findAll({
            where: { contactType: ['Customer', 'Both'] }
        });
        res.send(contacts.map(schemaJson));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findVendors = async (req, res) => {
    try {
        const contacts = await Contact.findAll({
            where: { contactType: ['Vendor', 'Both'] }
        });
        res.send(contacts.map(schemaJson));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
