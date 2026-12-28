const {
    SalesVoucherMain,
    SalesVoucherLineItems,
    SalesVoucherLineLedgers,
    Item,
    Contact,
    Ledger,
    Branch,
    User,
    Uom,
    Godown,
    sequelize
} = require('../../models');
const stockService = require('../../services/stockService');
const accountingService = require('../../services/accountingService');
const { STOCK_MOVEMENT_TYPES } = require('../../constants');

/**
 * Sales Voucher (Sales Invoice) Controller
 * Handles CRUD operations for Sales Invoices with stock impact
 * Stock Impact: Decreases inventory on creation
 */

// Create new sales voucher/invoice
exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        // 1. Create main sales voucher record
        const salesVoucher = await SalesVoucherMain.create(
            {
                ...mainData,
                createdBy: req.user?.userId || mainData.createdBy,
                createdOn: new Date()
            },
            { transaction }
        );

        // 2. Create line items if provided
        if (lineItems && lineItems.length > 0) {
            const items = lineItems.map(item => ({
                ...item,
                mainId: salesVoucher.id
            }));
            await SalesVoucherLineItems.bulkCreate(items, { transaction });

            // Update stock levels (decrease inventory)
            await stockService.updateStock(
                lineItems,
                STOCK_MOVEMENT_TYPES.OUT,
                {
                    transaction,
                    voucherType: 'SALES_VOUCHER',
                    voucherId: salesVoucher.id,
                    voucherDate: salesVoucher.voucherDate
                }
            );
        }

        // 3. Create ledger entries if provided
        if (lineLedgers && lineLedgers.length > 0) {
            const ledgers = lineLedgers.map(ledger => ({
                ...ledger,
                mainId: salesVoucher.id
            }));
            await SalesVoucherLineLedgers.bulkCreate(ledgers, { transaction });
            await accountingService.postVoucherLedgers(
                salesVoucher,
                ledgers,
                'SALES_VOUCHER',
                { transaction }
            );
        }

        await transaction.commit();

        // Fetch complete record with associations
        const result = await SalesVoucherMain.findByPk(salesVoucher.id, {
            include: [
                {
                    model: SalesVoucherLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: SalesVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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

// Get all sales vouchers with pagination
exports.findAll = async (req, res) => {
    try {
        const { page = 1, limit = 50, status, fiscalYear, branchId, contactId, fromDate, toDate } = req.query;
        const where = {};

        if (status) where.status = status;
        if (fiscalYear) where.fiscalYear = fiscalYear;
        if (branchId) where.branchId = branchId;
        if (contactId) where.contactId = contactId;

        // Date range filtering
        if (fromDate || toDate) {
            where.voucherDate = {};
            if (fromDate) where.voucherDate[sequelize.Op.gte] = fromDate;
            if (toDate) where.voucherDate[sequelize.Op.lte] = toDate;
        }

        const records = await SalesVoucherMain.findAndCountAll({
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

// Get single sales voucher by ID
exports.findOne = async (req, res) => {
    try {
        const record = await SalesVoucherMain.findByPk(req.params.id, {
            include: [
                {
                    model: SalesVoucherLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                {
                    model: SalesVoucherLineLedgers,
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
            return res.status(404).json({ error: 'Sales Voucher not found' });
        }

        res.json(record);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

// Update sales voucher
exports.update = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        const salesVoucher = await SalesVoucherMain.findByPk(req.params.id);
        if (!salesVoucher) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Sales Voucher not found' });
        }

        // Check if cancelled
        if (salesVoucher.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Sales Voucher' });
        }

        const previousDate = salesVoucher.voucherDate;

        // Update main record
        await salesVoucher.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        // Update line items (delete and re-create strategy)
        if (lineItems) {
            const previousLines = await SalesVoucherLineItems.findAll({
                where: { mainId: salesVoucher.id },
                transaction
            });
            const extra = stockService.extraToIssue(previousLines, lineItems);
            const validation = await stockService.validateStockAvailability(extra);
            if (!validation.valid) {
                await transaction.rollback();
                return res.status(400).json({
                    error: stockService.refusalMessage(validation),
                    stockErrors: validation.errors
                });
            }

            // Reverse previous stock impact
            await stockService.updateStock(
                previousLines,
                STOCK_MOVEMENT_TYPES.IN,
                { transaction, voucherDate: previousDate }
            );

            await SalesVoucherLineItems.destroy({
                where: { mainId: salesVoucher.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: salesVoucher.id
                }));
                await SalesVoucherLineItems.bulkCreate(items, { transaction });

                // Apply new stock impact
                await stockService.updateStock(
                    lineItems,
                    STOCK_MOVEMENT_TYPES.OUT,
                    {
                        transaction,
                        voucherType: 'SALES_VOUCHER',
                        voucherId: salesVoucher.id,
                        voucherDate: salesVoucher.voucherDate
                    }
                );
            }
        }

        // Update ledger entries
        if (lineLedgers) {
            await SalesVoucherLineLedgers.destroy({
                where: { mainId: salesVoucher.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: salesVoucher.id
                }));
                await SalesVoucherLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        // Fetch updated record
        const updated = await SalesVoucherMain.findByPk(salesVoucher.id, {
            include: [
                {
                    model: SalesVoucherLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: SalesVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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

// Soft delete (cancel) sales voucher
exports.delete = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const salesVoucher = await SalesVoucherMain.findByPk(req.params.id, {
            transaction,
            lock: transaction.LOCK.UPDATE
        });
        if (!salesVoucher) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Sales Voucher not found' });
        }
        if (salesVoucher.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Sales Voucher is already cancelled' });
        }

        // Reverse stock impact
        const lines = await SalesVoucherLineItems.findAll({
            where: { mainId: salesVoucher.id },
            transaction
        });
        await stockService.updateStock(
            lines,
            STOCK_MOVEMENT_TYPES.IN,
            { transaction, voucherDate: salesVoucher.voucherDate }
        );

        // Soft delete by setting isCancelled flag
        await salesVoucher.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        }, { transaction });

        await transaction.commit();
        res.json({ message: 'Sales Voucher cancelled successfully' });
    } catch (error) {
        await transaction.rollback();
        res.status(500).json({ error: error.message });
    }
};
