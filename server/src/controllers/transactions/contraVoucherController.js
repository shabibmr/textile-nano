const {
    ContraVoucherMain,
    ContraVoucherLineLedgers,
    Ledger,
    Branch,
    User,
    sequelize
} = require('../../models');

/**
 * Contra Voucher (Bank Voucher) Controller
 * Handles CRUD operations for Bank-to-Bank Transfers and Cash Deposits
 * Note: No contact, no ledger on main - only ledger entries
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineLedgers, ...mainData } = req.body;

        const contraVoucher = await ContraVoucherMain.create(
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
                mainId: contraVoucher.id
            }));
            await ContraVoucherLineLedgers.bulkCreate(ledgers, { transaction });
        }

        await transaction.commit();

        const result = await ContraVoucherMain.findByPk(contraVoucher.id, {
            include: [
                { model: ContraVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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
        const { page = 1, limit = 50, status, fiscalYear, branchId, fromDate, toDate } = req.query;
        const where = {};

        if (status) where.status = status;
        if (fiscalYear) where.fiscalYear = fiscalYear;
        if (branchId) where.branchId = branchId;

        if (fromDate || toDate) {
            where.voucherDate = {};
            if (fromDate) where.voucherDate[sequelize.Op.gte] = fromDate;
            if (toDate) where.voucherDate[sequelize.Op.lte] = toDate;
        }

        const records = await ContraVoucherMain.findAndCountAll({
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
        const record = await ContraVoucherMain.findByPk(req.params.id, {
            include: [
                {
                    model: ContraVoucherLineLedgers,
                    as: 'ledgerEntries',
                    include: [{ model: Ledger, as: 'ledger' }]
                },
                { model: Branch, as: 'branch' },
                { model: User, as: 'creator' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Contra Voucher not found' });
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

        const contraVoucher = await ContraVoucherMain.findByPk(req.params.id);
        if (!contraVoucher) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Contra Voucher not found' });
        }

        if (contraVoucher.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Contra Voucher' });
        }

        await contraVoucher.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineLedgers) {
            await ContraVoucherLineLedgers.destroy({
                where: { mainId: contraVoucher.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: contraVoucher.id
                }));
                await ContraVoucherLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        const updated = await ContraVoucherMain.findByPk(contraVoucher.id, {
            include: [
                { model: ContraVoucherLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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
        const contraVoucher = await ContraVoucherMain.findByPk(req.params.id);
        if (!contraVoucher) {
            return res.status(404).json({ error: 'Contra Voucher not found' });
        }

        await contraVoucher.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Contra Voucher cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
