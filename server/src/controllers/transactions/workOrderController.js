const {
    WorkOrderMain,
    WorkOrderLineItems,
    Item,
    User,
    Branch,
    Uom,
    sequelize
} = require('../../models');

/**
 * Work Order Controller
 * Handles CRUD operations for Production Work Orders
 * Stock Impact: Consumes raw materials, produces finished goods
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, ...mainData } = req.body;

        const workOrder = await WorkOrderMain.create(
            {
                ...mainData,
                createdBy: req.user?.id || mainData.createdBy,
                createdOn: new Date()
            },
            { transaction }
        );

        if (lineItems && lineItems.length > 0) {
            const items = lineItems.map(item => ({
                ...item,
                mainId: workOrder.id
            }));
            await WorkOrderLineItems.bulkCreate(items, { transaction });
        }

        await transaction.commit();

        const result = await WorkOrderMain.findByPk(workOrder.id, {
            include: [
                {
                    model: WorkOrderLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: Branch, as: 'branch' },
                { model: User, as: 'creator' }
            ]
        });

        res.status(201).json(result);
    } catch (error) {
        await transaction.rollback();
        res.status(400).json({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const { page = 1, limit = 50, status, fiscalYear, branchId } = req.query;
        const where = {};

        if (status) where.status = status;
        if (fiscalYear) where.fiscalYear = fiscalYear;
        if (branchId) where.branchId = branchId;

        const records = await WorkOrderMain.findAndCountAll({
            where,
            limit: parseInt(limit),
            offset: (parseInt(page) - 1) * parseInt(limit),
            include: [
                { model: Branch, as: 'branch' }
            ],
            order: [['voucherDate', 'DESC']]
        });

        res.json({
            data: records.rows,
            total: records.count,
            page: parseInt(page),
            totalPages: Math.ceil(records.count / limit)
        });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const record = await WorkOrderMain.findByPk(req.params.id, {
            include: [
                {
                    model: WorkOrderLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: Branch, as: 'branch' },
                { model: User, as: 'creator' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Work Order not found' });
        }

        res.json(record);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

exports.update = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, ...mainData } = req.body;

        const workOrder = await WorkOrderMain.findByPk(req.params.id);
        if (!workOrder) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Work Order not found' });
        }

        if (workOrder.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Work Order' });
        }

        await workOrder.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await WorkOrderLineItems.destroy({
                where: { mainId: workOrder.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: workOrder.id
                }));
                await WorkOrderLineItems.bulkCreate(items, { transaction });
            }
        }

        await transaction.commit();

        const updated = await WorkOrderMain.findByPk(workOrder.id, {
            include: [
                {
                    model: WorkOrderLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: Branch, as: 'branch' }
            ]
        });

        res.json(updated);
    } catch (error) {
        await transaction.rollback();
        res.status(400).json({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const workOrder = await WorkOrderMain.findByPk(req.params.id);
        if (!workOrder) {
            return res.status(404).json({ error: 'Work Order not found' });
        }

        await workOrder.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Work Order cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
