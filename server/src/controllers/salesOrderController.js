const { SalesOrder, SalesOrderItem, Product, Contact, sequelize } = require('../models');

exports.create = async (req, res) => {
    const t = await sequelize.transaction();
    try {
        const { items, ...orderData } = req.body;
        const tenantId = req.header('X-Tenant-Id');

        const order = await SalesOrder.create({
            ...orderData,
            tenantId
        }, { transaction: t });

        if (items && items.length > 0) {
            const orderItems = items.map(item => ({
                ...item,
                salesOrderId: order.id
            }));
            await SalesOrderItem.bulkCreate(orderItems, { transaction: t });
        }

        await t.commit();

        const fullOrder = await SalesOrder.findByPk(order.id, {
            include: [
                { model: SalesOrderItem, as: 'items', include: [{ model: Product, as: 'product' }] },
                { model: Contact, as: 'customer' }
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
        const orders = await SalesOrder.findAll({
            where: { tenantId },
            include: [
                { model: Contact, as: 'customer' }
            ]
        });
        res.send(orders);
    } catch (error) {
        res.status(500).send(error);
    }
};

exports.findOne = async (req, res) => {
    try {
        const order = await SalesOrder.findOne({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            },
            include: [
                { model: SalesOrderItem, as: 'items', include: [{ model: Product, as: 'product' }] },
                { model: Contact, as: 'customer' }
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

        const order = await SalesOrder.findOne({
            where: { id: req.params.id, tenantId }
        });

        if (!order) return res.status(404).send();

        await order.update(orderData, { transaction: t });

        if (items) {
            // Re-create items (simple strategy: delete and re-insert)
            await SalesOrderItem.destroy({
                where: { salesOrderId: order.id },
                transaction: t
            });

            const orderItems = items.map(item => ({
                ...item,
                salesOrderId: order.id
            }));
            await SalesOrderItem.bulkCreate(orderItems, { transaction: t });
        }

        await t.commit();

        const updatedOrder = await SalesOrder.findByPk(order.id, {
            include: [
                { model: SalesOrderItem, as: 'items', include: [{ model: Product, as: 'product' }] },
                { model: Contact, as: 'customer' }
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
        const order = await SalesOrder.destroy({
            where: {
                id: req.params.id,
                tenantId: req.header('X-Tenant-Id')
            }
        });
        if (!order) return res.status(404).send();
        res.send({ message: "Order deleted successfully!" });
    } catch (error) {
        res.status(500).send(error);
    }
};
