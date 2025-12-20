const { Contact, PriceList } = require('../models');

exports.create = async (req, res) => {
    try {
        const contact = await Contact.create(req.body);
        res.status(201).send(contact);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const { contactType } = req.query;
        const where = {};
        if (contactType) where.contactType = contactType;

        const contacts = await Contact.findAll({
            where,
            include: [{ model: PriceList }]
        });
        res.send(contacts);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const contact = await Contact.findByPk(req.params.id, {
            include: [{ model: PriceList }]
        });
        if (!contact) return res.status(404).send({ error: 'Contact not found' });
        res.send(contact);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const contact = await Contact.findByPk(req.params.id);
        if (!contact) return res.status(404).send({ error: 'Contact not found' });

        await contact.update(req.body);
        res.send(contact);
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
        res.send(contacts);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findVendors = async (req, res) => {
    try {
        const contacts = await Contact.findAll({
            where: { contactType: ['Vendor', 'Both'] }
        });
        res.send(contacts);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
