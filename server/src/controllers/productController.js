const { Product, Uom } = require('../models');

exports.create = async (req, res) => {
    try {
        const product = await Product.create({
            ...req.body,
            tenantId: req.header('X-Tenant-Id')
        });
        res.status(201).send(product);
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.findAll = async (req, res) => {
    try {
        const tenantId = req.header('X-Tenant-Id');
        const products = await Product.findAll({
            where: { tenantId },
            include: [{ model: Uom }]
        });
        res.send(products);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.findOne = async (req, res) => {
    try {
        const product = await Product.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            },
            include: [{ model: Uom }]
        });
        if (!product) return res.status(404).send();
        res.send(product);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.update = async (req, res) => {
    try {
        const product = await Product.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!product) return res.status(404).send();

        await product.update(req.body);
        res.send(product);
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.delete = async (req, res) => {
    try {
        const product = await Product.destroy({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!product) return res.status(404).send();
        res.send({ message: "Product deleted successfully!" });
    } catch (error) {
        res.status(500).send(error);
    }
};
