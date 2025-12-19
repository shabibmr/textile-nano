const { Contact } = require('../models');

exports.create = async (req, res) => {
    try {
        const contact = await Contact.create({
            ...req.body,
            tenantId: req.header('X-Tenant-Id')
        });
        res.status(201).send(contact);
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.findAll = async (req, res) => {
    try {
        const tenantId = req.header('X-Tenant-Id');
        const contacts = await Contact.findAll({ where: { tenantId } });
        res.send(contacts);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.findOne = async (req, res) => {
    try {
        const contact = await Contact.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!contact) return res.status(404).send();
        res.send(contact);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.update = async (req, res) => {
    try {
        const contact = await Contact.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!contact) return res.status(404).send();

        await contact.update(req.body);
        res.send(contact);
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.delete = async (req, res) => {
    try {
        const contact = await Contact.destroy({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!contact) return res.status(404).send();
        res.send({ message: "Contact deleted successfully!" });
    } catch (error) {
        res.status(500).send(error);
    }
};
