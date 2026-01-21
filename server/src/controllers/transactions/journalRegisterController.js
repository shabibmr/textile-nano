const {
    JournalRegisterMain,
    JournalRegisterLineLedgers,
    Ledger,
    Branch,
    User,
    sequelize
} = require('../../models');
const accountingService = require('../../services/accountingService');

/**
 * Journal Register (Journal Voucher) Controller
 * Handles CRUD operations for Journal Entries
 * Note: No contact association, no line items - only ledger entries
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineLedgers, ...mainData } = req.body;

        const journalRegister = await JournalRegisterMain.create(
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
                mainId: journalRegister.id
            }));

            // Validate debit/credit balance before posting
            const validation = accountingService.validateDebitCreditBalance(lineLedgers);
            if (!validation.valid) {
                throw new Error(
                    `Unbalanced journal entry: Debit=${validation.totalDebit}, Credit=${validation.totalCredit}`
                );
            }

            await JournalRegisterLineLedgers.bulkCreate(ledgers, { transaction });
        }

        await transaction.commit();

        const result = await JournalRegisterMain.findByPk(journalRegister.id, {
            include: [
                { model: JournalRegisterLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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

        const records = await JournalRegisterMain.findAndCountAll({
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
        const record = await JournalRegisterMain.findByPk(req.params.id, {
            include: [
                {
                    model: JournalRegisterLineLedgers,
                    as: 'ledgerEntries',
                    include: [{ model: Ledger, as: 'ledger' }]
                },
                { model: Branch, as: 'branch' },
                { model: User, as: 'creator' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Journal Register not found' });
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

        const journalRegister = await JournalRegisterMain.findByPk(req.params.id);
        if (!journalRegister) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Journal Register not found' });
        }

        if (journalRegister.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Journal Register' });
        }

        await journalRegister.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineLedgers) {
            await JournalRegisterLineLedgers.destroy({
                where: { mainId: journalRegister.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: journalRegister.id
                }));
                await JournalRegisterLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        const updated = await JournalRegisterMain.findByPk(journalRegister.id, {
            include: [
                { model: JournalRegisterLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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
        const journalRegister = await JournalRegisterMain.findByPk(req.params.id);
        if (!journalRegister) {
            return res.status(404).json({ error: 'Journal Register not found' });
        }

        await journalRegister.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Journal Register cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
