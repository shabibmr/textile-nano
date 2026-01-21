const {
    GodownTransferMain,
    GodownTransferLineItems,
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
 * Godown Transfer Controller
 * Handles CRUD operations for Inter-Warehouse Transfers
 * Stock Impact: Transfers stock from one godown to another
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, ...mainData } = req.body;

        const godownTransfer = await GodownTransferMain.create(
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
                mainId: godownTransfer.id
            }));
            await GodownTransferLineItems.bulkCreate(items, { transaction });

            // Transfer stock: OUT from source godown
            const itemsWithFromGodown = lineItems.map(item => ({
                ...item,
                godownId: godownTransfer.fromGodownId
            }));
            await stockService.updateStock(
                itemsWithFromGodown,
                STOCK_MOVEMENT_TYPES.TRANSFER_OUT,
                {
                    transaction,
                    voucherType: 'GODOWN_TRANSFER',
                    voucherId: godownTransfer.id,
                    voucherDate: godownTransfer.voucherDate
                }
            );

            // Transfer stock: IN to destination godown
            const itemsWithToGodown = lineItems.map(item => ({
                ...item,
                godownId: godownTransfer.toGodownId
            }));
            await stockService.updateStock(
                itemsWithToGodown,
                STOCK_MOVEMENT_TYPES.TRANSFER_IN,
                {
                    transaction,
                    voucherType: 'GODOWN_TRANSFER',
                    voucherId: godownTransfer.id,
                    voucherDate: godownTransfer.voucherDate
                }
            );
        }

        await transaction.commit();

        const result = await GodownTransferMain.findByPk(godownTransfer.id, {
            include: [
                {
                    model: GodownTransferLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: Branch, as: 'branch' },
                { model: Godown, as: 'fromGodown' },
                { model: Godown, as: 'toGodown' },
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
        const { page = 1, limit = 50, status, fiscalYear, branchId, fromGodownId, toGodownId } = req.query;
        const where = {};

        if (status) where.status = status;
        if (fiscalYear) where.fiscalYear = fiscalYear;
        if (branchId) where.branchId = branchId;
        if (fromGodownId) where.fromGodownId = fromGodownId;
        if (toGodownId) where.toGodownId = toGodownId;

        const records = await GodownTransferMain.findAndCountAll({
            where,
            limit: parseInt(limit),
            offset: (parseInt(page) - 1) * parseInt(limit),
            include: [
                { model: Branch, as: 'branch' },
                { model: Godown, as: 'fromGodown' },
                { model: Godown, as: 'toGodown' }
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
        const record = await GodownTransferMain.findByPk(req.params.id, {
            include: [
                {
                    model: GodownTransferLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: Branch, as: 'branch' },
                { model: Godown, as: 'fromGodown' },
                { model: Godown, as: 'toGodown' },
                { model: User, as: 'creator' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Godown Transfer not found' });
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

        const godownTransfer = await GodownTransferMain.findByPk(req.params.id);
        if (!godownTransfer) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Godown Transfer not found' });
        }

        if (godownTransfer.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Godown Transfer' });
        }

        await godownTransfer.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await GodownTransferLineItems.destroy({
                where: { mainId: godownTransfer.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: godownTransfer.id
                }));
                await GodownTransferLineItems.bulkCreate(items, { transaction });
            }
        }

        await transaction.commit();

        const updated = await GodownTransferMain.findByPk(godownTransfer.id, {
            include: [
                {
                    model: GodownTransferLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: Branch, as: 'branch' },
                { model: Godown, as: 'fromGodown' },
                { model: Godown, as: 'toGodown' }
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
        const godownTransfer = await GodownTransferMain.findByPk(req.params.id);
        if (!godownTransfer) {
            return res.status(404).json({ error: 'Godown Transfer not found' });
        }

        await godownTransfer.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Godown Transfer cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
