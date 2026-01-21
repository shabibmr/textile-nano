const {
    StockJournalMain,
    StockJournalLineItems,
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
 * Stock Journal Controller
 * Handles CRUD operations for Stock Adjustments
 * Stock Impact: Can increase or decrease inventory (adjustments)
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, ...mainData } = req.body;

        const stockJournal = await StockJournalMain.create(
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
                mainId: stockJournal.id
            }));
            await StockJournalLineItems.bulkCreate(items, { transaction });

            // Adjust stock (quantity can be positive or negative)
            await stockService.updateStock(
                lineItems,
                STOCK_MOVEMENT_TYPES.ADJUSTMENT,
                {
                    transaction,
                    voucherType: 'STOCK_JOURNAL',
                    voucherId: stockJournal.id,
                    voucherDate: stockJournal.voucherDate
                }
            );
        }

        await transaction.commit();

        const result = await StockJournalMain.findByPk(stockJournal.id, {
            include: [
                {
                    model: StockJournalLineItems,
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

        const records = await StockJournalMain.findAndCountAll({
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
        const record = await StockJournalMain.findByPk(req.params.id, {
            include: [
                {
                    model: StockJournalLineItems,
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
            return res.status(404).json({ error: 'Stock Journal not found' });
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

        const stockJournal = await StockJournalMain.findByPk(req.params.id);
        if (!stockJournal) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Stock Journal not found' });
        }

        if (stockJournal.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Stock Journal' });
        }

        await stockJournal.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await StockJournalLineItems.destroy({
                where: { mainId: stockJournal.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: stockJournal.id
                }));
                await StockJournalLineItems.bulkCreate(items, { transaction });
            }
        }

        await transaction.commit();

        const updated = await StockJournalMain.findByPk(stockJournal.id, {
            include: [
                {
                    model: StockJournalLineItems,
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
        const stockJournal = await StockJournalMain.findByPk(req.params.id);
        if (!stockJournal) {
            return res.status(404).json({ error: 'Stock Journal not found' });
        }

        await stockJournal.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Stock Journal cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
