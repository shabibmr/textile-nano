const accountingService = require('../../services/accountingService');
const {
    ReceiptVoucherMain,
    ReceiptVoucherLineLedgers,
    Contact,
    Ledger,
    Branch,
    User,
    sequelize
} = require('../../models');

/**
 * Receipt Voucher Controller
 * Handles CRUD operations for Receipt Vouchers (Cash/Bank Receipts)
 * Note: No line items, only ledger entries
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineLedgers, ...mainData } = req.body;

        const receiptVoucher = await ReceiptVoucherMain.create(
            {
                ...mainData,
                createdBy: req.user?.userId || mainData.createdBy,
                createdOn: new Date()
            },
            { transaction }
        );

        if (lineLedgers && lineLedgers.length > 0) {
            const ledgers = lineLedgers.map(ledger => ({
                ...ledger,
                mainId: receiptVoucher.id
            }));
            await ReceiptVoucherLineLedgers.bulkCreate(ledgers, { transaction });
            await accountingService.postVoucherLedgers(
                receiptVoucher,
                ledgers,
                'RECEIPT_VOUCHER',
                { transaction }
            );
        }

        await transaction.commit();

        const result = await ReceiptVoucherMain.findByPk(receiptVoucher.id, {
            include: [
                { model: ReceiptVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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

        const records = await ReceiptVoucherMain.findAndCountAll({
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
        const record = await ReceiptVoucherMain.findByPk(req.params.id, {
            include: [
                {
                    model: ReceiptVoucherLineLedgers,
                    as: 'ledgerEntries',
                    include: [{ model: Ledger, as: 'ledger' }]
                },
                { model: Contact, as: 'contact' },
                { model: Ledger, as: 'ledger' },
                { model: Branch, as: 'branch' },
                { model: User, as: 'creator' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Receipt Voucher not found' });
        }

        res.json(record);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

exports.update = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineLedgers, ...mainData } = req.body;

        const receiptVoucher = await ReceiptVoucherMain.findByPk(req.params.id);
        if (!receiptVoucher) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Receipt Voucher not found' });
        }

        if (receiptVoucher.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Receipt Voucher' });
        }

        await receiptVoucher.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineLedgers) {
            await ReceiptVoucherLineLedgers.destroy({
                where: { mainId: receiptVoucher.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: receiptVoucher.id
                }));
                await ReceiptVoucherLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        const updated = await ReceiptVoucherMain.findByPk(receiptVoucher.id, {
            include: [
                { model: ReceiptVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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
    try {
        const receiptVoucher = await ReceiptVoucherMain.findByPk(req.params.id);
        if (!receiptVoucher) {
            return res.status(404).json({ error: 'Receipt Voucher not found' });
        }

        await receiptVoucher.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Receipt Voucher cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
