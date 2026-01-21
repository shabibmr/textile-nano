const {
    WastageEntriesMain,
    WastageEntriesLineItems,
    Item,
    User,
    Branch,
    Uom,
    Godown,
    sequelize
} = require('../../models');
const stockService = require('../../services/stockService');
const { STOCK_MOVEMENT_TYPES } = require('../../constants');

/**
 * Wastage Entries Controller
 * Handles CRUD operations for Wastage/Damage Tracking
 * Stock Impact: Decreases inventory (wastage/damage)
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, ...mainData } = req.body;

        const wastageEntry = await WastageEntriesMain.create(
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
                mainId: wastageEntry.id
            }));
            await WastageEntriesLineItems.bulkCreate(items, { transaction });

            // Decrease stock (wastage/damage)
            await stockService.updateStock(
                lineItems,
                STOCK_MOVEMENT_TYPES.WASTAGE,
                {
                    transaction,
                    voucherType: 'WASTAGE_ENTRY',
                    voucherId: wastageEntry.id,
                    voucherDate: wastageEntry.voucherDate
                }
            );
        }

        await transaction.commit();

        const result = await WastageEntriesMain.findByPk(wastageEntry.id, {
            include: [
                {
                    model: WastageEntriesLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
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
        const { page = 1, limit = 50, status, fiscalYear, branchId, godownId } = req.query;
        const where = {};

        if (status) where.status = status;
        if (fiscalYear) where.fiscalYear = fiscalYear;
        if (branchId) where.branchId = branchId;
        if (godownId) where.godownId = godownId;

        const records = await WastageEntriesMain.findAndCountAll({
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
        const record = await WastageEntriesMain.findByPk(req.params.id, {
            include: [
                {
                    model: WastageEntriesLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: Branch, as: 'branch' },
                { model: User, as: 'creator' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Wastage Entry not found' });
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

        const wastageEntry = await WastageEntriesMain.findByPk(req.params.id);
        if (!wastageEntry) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Wastage Entry not found' });
        }

        if (wastageEntry.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Wastage Entry' });
        }

        await wastageEntry.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await WastageEntriesLineItems.destroy({
                where: { mainId: wastageEntry.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: wastageEntry.id
                }));
                await WastageEntriesLineItems.bulkCreate(items, { transaction });
            }
        }

        await transaction.commit();

        const updated = await WastageEntriesMain.findByPk(wastageEntry.id, {
            include: [
                {
                    model: WastageEntriesLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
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
        const wastageEntry = await WastageEntriesMain.findByPk(req.params.id);
        if (!wastageEntry) {
            return res.status(404).json({ error: 'Wastage Entry not found' });
        }

        await wastageEntry.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Wastage Entry cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
