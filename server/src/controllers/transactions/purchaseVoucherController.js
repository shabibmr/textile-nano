const {
    PurchaseVoucherMain,
    PurchaseVoucherLineItems,
    PurchaseVoucherLineLedgers,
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
 * Purchase Voucher (Purchase Invoice) Controller
 * Handles CRUD operations for Purchase Invoices with stock impact
 * Stock Impact: Increases inventory on creation
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        const purchaseVoucher = await PurchaseVoucherMain.create(
            {
                ...mainData,
                createdBy: req.user?.userId || mainData.createdBy,
                createdOn: new Date()
            },
            { transaction }
        );

        if (lineItems && lineItems.length > 0) {
            const items = lineItems.map(item => ({
                ...item,
                mainId: purchaseVoucher.id
            }));
            await PurchaseVoucherLineItems.bulkCreate(items, { transaction });

            // Update stock levels (increase inventory)
            await stockService.updateStock(
                lineItems,
                STOCK_MOVEMENT_TYPES.IN,
                {
                    transaction,
                    voucherType: 'PURCHASE_VOUCHER',
                    voucherId: purchaseVoucher.id,
                    voucherDate: purchaseVoucher.voucherDate
                }
            );
        }

        if (lineLedgers && lineLedgers.length > 0) {
            const ledgers = lineLedgers.map(ledger => ({
                ...ledger,
                mainId: purchaseVoucher.id
            }));
            await PurchaseVoucherLineLedgers.bulkCreate(ledgers, { transaction });
            await accountingService.postVoucherLedgers(
                purchaseVoucher,
                ledgers,
                'PURCHASE_VOUCHER',
                { transaction }
            );
        }

        await transaction.commit();

        const result = await PurchaseVoucherMain.findByPk(purchaseVoucher.id, {
            include: [
                {
                    model: PurchaseVoucherLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: PurchaseVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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

exports.findAll = async (req, res) => {
    try {
        const { page = 1, limit = 50, status, fiscalYear, branchId, contactId, fromDate, toDate } = req.query;
        const where = {};

        if (status) where.status = status;
        if (fiscalYear) where.fiscalYear = fiscalYear;
        if (branchId) where.branchId = branchId;
        if (contactId) where.contactId = contactId;

        if (fromDate || toDate) {
            where.voucherDate = {};
            if (fromDate) where.voucherDate[sequelize.Op.gte] = fromDate;
            if (toDate) where.voucherDate[sequelize.Op.lte] = toDate;
        }

        const records = await PurchaseVoucherMain.findAndCountAll({
            where,
            limit: parseInt(limit),
            offset: (parseInt(page) - 1) * parseInt(limit),
            include: [
                { model: Contact, as: 'contact' },
                { model: Ledger, as: 'ledger' },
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
        const record = await PurchaseVoucherMain.findByPk(req.params.id, {
            include: [
                {
                    model: PurchaseVoucherLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                {
                    model: PurchaseVoucherLineLedgers,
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
            return res.status(404).json({ error: 'Purchase Voucher not found' });
        }

        res.json(record);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

exports.update = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        const purchaseVoucher = await PurchaseVoucherMain.findByPk(req.params.id);
        if (!purchaseVoucher) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Purchase Voucher not found' });
        }

        if (purchaseVoucher.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Purchase Voucher' });
        }

        const previousDate = purchaseVoucher.voucherDate;

        await purchaseVoucher.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            // Reverse previous stock impact
            const previousLines = await PurchaseVoucherLineItems.findAll({
                where: { mainId: purchaseVoucher.id },
                transaction
            });
            await stockService.updateStock(
                previousLines,
                STOCK_MOVEMENT_TYPES.OUT,
                { transaction, voucherDate: previousDate }
            );

            await PurchaseVoucherLineItems.destroy({
                where: { mainId: purchaseVoucher.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: purchaseVoucher.id
                }));
                await PurchaseVoucherLineItems.bulkCreate(items, { transaction });

                // Apply new stock impact
                await stockService.updateStock(
                    lineItems,
                    STOCK_MOVEMENT_TYPES.IN,
                    {
                        transaction,
                        voucherType: 'PURCHASE_VOUCHER',
                        voucherId: purchaseVoucher.id,
                        voucherDate: purchaseVoucher.voucherDate
                    }
                );
            }
        }

        if (lineLedgers) {
            await PurchaseVoucherLineLedgers.destroy({
                where: { mainId: purchaseVoucher.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: purchaseVoucher.id
                }));
                await PurchaseVoucherLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        const updated = await PurchaseVoucherMain.findByPk(purchaseVoucher.id, {
            include: [
                {
                    model: PurchaseVoucherLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: PurchaseVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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

exports.delete = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const purchaseVoucher = await PurchaseVoucherMain.findByPk(req.params.id, {
            transaction,
            lock: transaction.LOCK.UPDATE
        });
        if (!purchaseVoucher) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Purchase Voucher not found' });
        }
        if (purchaseVoucher.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Purchase Voucher is already cancelled' });
        }

        // Reverse stock impact
        const lines = await PurchaseVoucherLineItems.findAll({
            where: { mainId: purchaseVoucher.id },
            transaction
        });
        await stockService.updateStock(
            lines,
            STOCK_MOVEMENT_TYPES.OUT,
            { transaction, voucherDate: purchaseVoucher.voucherDate }
        );

        // Soft delete by setting isCancelled flag
        await purchaseVoucher.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        }, { transaction });

        await transaction.commit();
        res.json({ message: 'Purchase Voucher cancelled successfully' });
    } catch (error) {
        await transaction.rollback();
        res.status(500).json({ error: error.message });
    }
};
