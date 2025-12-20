const { PurchaseOrder, PurchaseOrderItem, Product, Contact, sequelize } = require('../models');

exports.create = async (req, res) => {
    const t = await sequelize.transaction();
    try {
        const { items, ...orderData } = req.body;
        const tenantId = req.header('X-Tenant-Id');

        const order = await PurchaseOrder.create({
            ...orderData,
            tenantId
        }, { transaction: t });

        if (items && items.length > 0) {
            const orderItems = items.map(item => ({
                ...item,
                purchaseOrderId: order.id
            }));
            await PurchaseOrderItem.bulkCreate(orderItems, { transaction: t });
        }

        await t.commit();

        const fullOrder = await PurchaseOrder.findByPk(order.id, {
            include: [
                { model: PurchaseOrderItem, as: 'items', include: [{ model: Product, as: 'product' }] },
                { model: Contact, as: 'supplier' }
            ]
        });

        res.status(201).send(fullOrder);
    } catch (error) {
        await t.rollback();
        res.status(400).send(error);
    }
};

exports.findAll = async (req, res) => {
    try {
        const tenantId = req.header('X-Tenant-Id');
        const orders = await PurchaseOrder.findAll({
            where: { tenantId },
            include: [
                { model: Contact, as: 'supplier' }
            ]
        });
        res.send(orders);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.findOne = async (req, res) => {
    try {
        const order = await PurchaseOrder.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            },
            include: [
                { model: PurchaseOrderItem, as: 'items', include: [{ model: Product, as: 'product' }] },
                { model: Contact, as: 'supplier' }
            ]
        });
        if (!order) return res.status(404).send();
        res.send(order);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.update = async (req, res) => {
    const t = await sequelize.transaction();
    try {
        const { items, ...orderData } = req.body;
        const tenantId = req.header('X-Tenant-Id');

        const order = await PurchaseOrder.findOne({
            where: { id: req.params.id, tenantId }
        });

        if (!order) return res.status(404).send();

        await order.update(orderData, { transaction: t });

        if (items) {
            // Re-create items (simple strategy: delete and re-insert)
            await PurchaseOrderItem.destroy({
                where: { purchaseOrderId: order.id },
                transaction: t
            });

            const orderItems = items.map(item => ({
                ...item,
                purchaseOrderId: order.id
            }));
            await PurchaseOrderItem.bulkCreate(orderItems, { transaction: t });
        }

        await t.commit();

        const updatedOrder = await PurchaseOrder.findByPk(order.id, {
            include: [
                { model: PurchaseOrderItem, as: 'items', include: [{ model: Product, as: 'product' }] },
                { model: Contact, as: 'supplier' }
            ]
        });

        res.send(updatedOrder);
    } catch (error) {
        await t.rollback();
        res.status(400).send(error);
    }
};

exports.delete = async (req, res) => {
    try {
        const order = await PurchaseOrder.destroy({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!order) return res.status(404).send();
        res.send({ message: "Purchase order deleted successfully!" });
    } catch (error) {
        res.status(500).send(error);
    }
};
