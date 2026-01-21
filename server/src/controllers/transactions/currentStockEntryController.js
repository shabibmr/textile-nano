const {
    CurrentStockEntryMain,
    CurrentStockEntryLineItems,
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
 * Current Stock Entry Controller
 * Handles CRUD operations for Opening Stock/Current Stock Entries
 * Stock Impact: Sets opening stock balances
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, ...mainData } = req.body;

        const currentStockEntry = await CurrentStockEntryMain.create(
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
                mainId: currentStockEntry.id
            }));
            await CurrentStockEntryLineItems.bulkCreate(items, { transaction });

            // Set opening stock balances
            await stockService.updateStock(
                lineItems,
                STOCK_MOVEMENT_TYPES.OPENING_STOCK,
                {
                    transaction,
                    voucherType: 'CURRENT_STOCK_ENTRY',
                    voucherId: currentStockEntry.id,
                    voucherDate: currentStockEntry.voucherDate
                }
            );
        }

        await transaction.commit();

        const result = await CurrentStockEntryMain.findByPk(currentStockEntry.id, {
            include: [
                {
                    model: CurrentStockEntryLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: Branch, as: 'branch' },
                { model: Godown, as: 'godown' },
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

        const records = await CurrentStockEntryMain.findAndCountAll({
            where,
            limit: parseInt(limit),
            offset: (parseInt(page) - 1) * parseInt(limit),
            include: [
                { model: Branch, as: 'branch' },
                { model: Godown, as: 'godown' }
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
        const record = await CurrentStockEntryMain.findByPk(req.params.id, {
            include: [
                {
                    model: CurrentStockEntryLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: Branch, as: 'branch' },
                { model: Godown, as: 'godown' },
                { model: User, as: 'creator' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Current Stock Entry not found' });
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

        const currentStockEntry = await CurrentStockEntryMain.findByPk(req.params.id);
        if (!currentStockEntry) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Current Stock Entry not found' });
        }

        if (currentStockEntry.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Current Stock Entry' });
        }

        await currentStockEntry.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await CurrentStockEntryLineItems.destroy({
                where: { mainId: currentStockEntry.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: currentStockEntry.id
                }));
                await CurrentStockEntryLineItems.bulkCreate(items, { transaction });
            }
        }

        await transaction.commit();

        const updated = await CurrentStockEntryMain.findByPk(currentStockEntry.id, {
            include: [
                {
                    model: CurrentStockEntryLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: Branch, as: 'branch' },
                { model: Godown, as: 'godown' }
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
        const currentStockEntry = await CurrentStockEntryMain.findByPk(req.params.id);
        if (!currentStockEntry) {
            return res.status(404).json({ error: 'Current Stock Entry not found' });
        }

        await currentStockEntry.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Current Stock Entry cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
