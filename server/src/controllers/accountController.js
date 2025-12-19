const { Account } = require('../models');

exports.create = async (req, res) => {
    try {
        const account = await Account.create({
            ...req.body,
            tenantId: req.header('X-Tenant-Id')
        });
        res.status(201).send(account);
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.findAll = async (req, res) => {
    try {
        const tenantId = req.header('X-Tenant-Id');
        const accounts = await Account.findAll({ where: { tenantId } });
        res.send(accounts);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.findOne = async (req, res) => {
    try {
        const account = await Account.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!account) return res.status(404).send();
        res.send(account);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.update = async (req, res) => {
    const updates = Object.keys(req.body);
    try {
        const account = await Account.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!account) return res.status(404).send();

        updates.forEach((update) => account[update] = req.body[update]);
        await account.save();
        res.send(account);
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.delete = async (req, res) => {
    try {
        const account = await Account.destroy({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!account) return res.status(404).send();
        res.send({ message: "Account deleted successfully!" });
    } catch (error) {
        res.status(500).send(error);
    }
};
