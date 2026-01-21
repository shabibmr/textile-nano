const {
    PaymentVoucherMain,
    PaymentVoucherLineLedgers,
    Contact,
    Ledger,
    Branch,
    User,
    sequelize
} = require('../../models');
const accountingService = require('../../services/accountingService');

/**
 * Payment Voucher Controller
 * Handles CRUD operations for Payment Vouchers (Cash/Bank Payments)
 * Note: No line items, only ledger entries
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineLedgers, ...mainData } = req.body;

        const paymentVoucher = await PaymentVoucherMain.create(
            {
                ...mainData,
                createdBy: req.user?.id || mainData.createdBy,
                createdOn: new Date()
            },
            { transaction }
        );

        if (lineLedgers && lineLedgers.length > 0) {
            const ledgers = lineLedgers.map(ledger => ({
                ...ledger,
                mainId: paymentVoucher.id
            }));
            await PaymentVoucherLineLedgers.bulkCreate(ledgers, { transaction });

            // Post to accounting ledgers
            await accountingService.postToLedgers(
                paymentVoucher.id,
                lineLedgers,
                { transaction }
            );
        }

        await transaction.commit();

        const result = await PaymentVoucherMain.findByPk(paymentVoucher.id, {
            include: [
                { model: PaymentVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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

        const records = await PaymentVoucherMain.findAndCountAll({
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
        const record = await PaymentVoucherMain.findByPk(req.params.id, {
            include: [
                {
                    model: PaymentVoucherLineLedgers,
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
            return res.status(404).json({ error: 'Payment Voucher not found' });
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

        const paymentVoucher = await PaymentVoucherMain.findByPk(req.params.id);
        if (!paymentVoucher) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Payment Voucher not found' });
        }

        if (paymentVoucher.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Payment Voucher' });
        }

        await paymentVoucher.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineLedgers) {
            // Reverse previous accounting entries would be handled by delete/recreate
            await PaymentVoucherLineLedgers.destroy({
                where: { mainId: paymentVoucher.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: paymentVoucher.id
                }));
                await PaymentVoucherLineLedgers.bulkCreate(ledgers, { transaction });

                // Post new accounting entries
                await accountingService.postToLedgers(
                    paymentVoucher.id,
                    lineLedgers,
                    { transaction }
                );
            }
        }

        await transaction.commit();

        const updated = await PaymentVoucherMain.findByPk(paymentVoucher.id, {
            include: [
                { model: PaymentVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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
        const paymentVoucher = await PaymentVoucherMain.findByPk(req.params.id);
        if (!paymentVoucher) {
            return res.status(404).json({ error: 'Payment Voucher not found' });
        }

        // Accounting entries deleted via cascade

        await paymentVoucher.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Payment Voucher cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
