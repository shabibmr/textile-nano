const { Uom } = require('../models');

exports.create = async (req, res) => {
    try {
        const uom = await Uom.create({
            ...req.body,
            tenantId: req.header('X-Tenant-Id')
        });
        res.status(201).send(uom);
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.findAll = async (req, res) => {
    try {
        const tenantId = req.header('X-Tenant-Id');
        const uoms = await Uom.findAll({ where: { tenantId } });
        res.send(uoms);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.findOne = async (req, res) => {
    try {
        const uom = await Uom.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!uom) return res.status(404).send();
        res.send(uom);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.update = async (req, res) => {
    try {
        const uom = await Uom.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!uom) return res.status(404).send();

        await uom.update(req.body);
        res.send(uom);
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.delete = async (req, res) => {
    try {
        const uom = await Uom.destroy({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!uom) return res.status(404).send();
        res.send({ message: "Uom deleted successfully!" });
    } catch (error) {
        res.status(500).send(error);
    }
};
