const {
    SalesOrderMain,
    SalesOrderLineItems,
    SalesOrderLineLedgers,
    Item,
    Contact,
    Ledger,
    Branch,
    User,
    Uom,
    Godown,
    sequelize
} = require('../../models');

/**
 * Sales Order Controller
 * Handles CRUD operations for Sales Orders with line items and ledger entries
 */

// Create new sales order
exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        // 1. Create main sales order record
        const salesOrder = await SalesOrderMain.create(
            {
                ...mainData,
                createdBy: req.user?.id || mainData.createdBy,
                createdOn: new Date()
            },
            { transaction }
        );

        // 2. Create line items if provided
        if (lineItems && lineItems.length > 0) {
            const items = lineItems.map(item => ({
                ...item,
                mainId: salesOrder.id
            }));
            await SalesOrderLineItems.bulkCreate(items, { transaction });
        }

        // 3. Create ledger entries if provided
        if (lineLedgers && lineLedgers.length > 0) {
            const ledgers = lineLedgers.map(ledger => ({
                ...ledger,
                mainId: salesOrder.id
            }));
            await SalesOrderLineLedgers.bulkCreate(ledgers, { transaction });
        }

        await transaction.commit();

        // Fetch complete record with associations
        const result = await SalesOrderMain.findByPk(salesOrder.id, {
            include: [
                {
                    model: SalesOrderLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: SalesOrderLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
                { model: Contact, as: 'contact' },
                { model: Ledger, as: 'ledger' },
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

// Get all sales orders with pagination
exports.findAll = async (req, res) => {
    try {
        const { page = 1, limit = 50, status, fiscalYear, branchId, contactId } = req.query;
        const where = {};

        if (status) where.status = status;
        if (fiscalYear) where.fiscalYear = fiscalYear;
        if (branchId) where.branchId = branchId;
        if (contactId) where.contactId = contactId;

        const records = await SalesOrderMain.findAndCountAll({
            where,
            limit: parseInt(limit),
            offset: (parseInt(page) - 1) * parseInt(limit),
            include: [
                { model: Contact, as: 'contact' },
                { model: Ledger, as: 'ledger' },
                { model: Branch, as: 'branch' }
            ],
            order: [['voucherDate', 'DESC'], ['createdOn', 'DESC']]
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

// Get single sales order by ID
exports.findOne = async (req, res) => {
    try {
        const record = await SalesOrderMain.findByPk(req.params.id, {
            include: [
                {
                    model: SalesOrderLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                {
                    model: SalesOrderLineLedgers,
                    as: 'ledgerEntries',
                    include: [{ model: Ledger, as: 'ledger' }]
                },
                { model: Contact, as: 'contact' },
                { model: Ledger, as: 'ledger' },
                { model: Branch, as: 'branch' },
                { model: User, as: 'creator' },
                { model: User, as: 'modifier' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Sales Order not found' });
        }

        res.json(record);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

// Update sales order
exports.update = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        const salesOrder = await SalesOrderMain.findByPk(req.params.id);
        if (!salesOrder) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Sales Order not found' });
        }

        // Check if cancelled
        if (salesOrder.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Sales Order' });
        }

        // Update main record
        await salesOrder.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        // Update line items (delete and re-create strategy)
        if (lineItems) {
            await SalesOrderLineItems.destroy({
                where: { mainId: salesOrder.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: salesOrder.id
                }));
                await SalesOrderLineItems.bulkCreate(items, { transaction });
            }
        }

        // Update ledger entries
        if (lineLedgers) {
            await SalesOrderLineLedgers.destroy({
                where: { mainId: salesOrder.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: salesOrder.id
                }));
                await SalesOrderLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        // Fetch updated record
        const updated = await SalesOrderMain.findByPk(salesOrder.id, {
            include: [
                {
                    model: SalesOrderLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: SalesOrderLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
                { model: Contact, as: 'contact' },
                { model: Ledger, as: 'ledger' },
                { model: Branch, as: 'branch' }
            ]
        });

        res.json(updated);
    } catch (error) {
        await transaction.rollback();
        res.status(400).json({ error: error.message });
    }
};

// Soft delete (cancel) sales order
exports.delete = async (req, res) => {
    try {
        const salesOrder = await SalesOrderMain.findByPk(req.params.id);
        if (!salesOrder) {
            return res.status(404).json({ error: 'Sales Order not found' });
        }

        // Soft delete by setting isCancelled flag
        await salesOrder.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Sales Order cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
