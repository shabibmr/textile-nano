const { Contact } = require('../models');
const { fromSchemaBody, schemaJson } = require('./genericController');

exports.create = async (req, res) => {
    try {
        const contact = await Contact.create(fromSchemaBody(Contact, req.body));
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
        const deleted = await Contact.destroy({
            where: { contactId: req.params.id }
        });
        if (!deleted) return res.status(404).send({ error: 'Contact not found' });
        res.send({ message: 'Contact deleted successfully' });
    } catch (error) {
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
