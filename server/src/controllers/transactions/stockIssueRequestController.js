const {
    StockIssueRequestMain,
    StockIssueRequestLineItems,
    Item,
    User,
    Branch,
    Uom,
    Godown,
    sequelize
} = require('../../models');

/**
 * Stock Issue Request Controller
 * Handles CRUD operations for Stock Issue Requests
 * Stock Impact: Decreases inventory when approved/issued
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, ...mainData } = req.body;

        const stockIssueRequest = await StockIssueRequestMain.create(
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
                mainId: stockIssueRequest.id
            }));
            await StockIssueRequestLineItems.bulkCreate(items, { transaction });
        }

        await transaction.commit();

        const result = await StockIssueRequestMain.findByPk(stockIssueRequest.id, {
            include: [
                {
                    model: StockIssueRequestLineItems,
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

        const records = await StockIssueRequestMain.findAndCountAll({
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
        const record = await StockIssueRequestMain.findByPk(req.params.id, {
            include: [
                {
                    model: StockIssueRequestLineItems,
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
            return res.status(404).json({ error: 'Stock Issue Request not found' });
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

        const stockIssueRequest = await StockIssueRequestMain.findByPk(req.params.id);
        if (!stockIssueRequest) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Stock Issue Request not found' });
        }

        if (stockIssueRequest.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Stock Issue Request' });
        }

        await stockIssueRequest.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await StockIssueRequestLineItems.destroy({
                where: { mainId: stockIssueRequest.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: stockIssueRequest.id
                }));
                await StockIssueRequestLineItems.bulkCreate(items, { transaction });
            }
        }

        await transaction.commit();

        const updated = await StockIssueRequestMain.findByPk(stockIssueRequest.id, {
            include: [
                {
                    model: StockIssueRequestLineItems,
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
        const stockIssueRequest = await StockIssueRequestMain.findByPk(req.params.id);
        if (!stockIssueRequest) {
            return res.status(404).json({ error: 'Stock Issue Request not found' });
        }

        await stockIssueRequest.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Stock Issue Request cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
