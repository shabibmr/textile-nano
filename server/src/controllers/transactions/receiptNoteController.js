const {
    ReceiptNoteMain,
    ReceiptNoteLineItems,
    ReceiptNoteLineLedgers,
    Item,
    Contact,
    Ledger,
    Branch,
    User,
    Uom,
    sequelize
} = require('../../models');

/**
 * Receipt Note Controller
 * Handles CRUD operations for Receipt Notes (Goods Receipt)
 * Stock Impact: Increases inventory on creation
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        const receiptNote = await ReceiptNoteMain.create(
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
                mainId: receiptNote.id
            }));
            await ReceiptNoteLineItems.bulkCreate(items, { transaction });
        }

        if (lineLedgers && lineLedgers.length > 0) {
            const ledgers = lineLedgers.map(ledger => ({
                ...ledger,
                mainId: receiptNote.id
            }));
            await ReceiptNoteLineLedgers.bulkCreate(ledgers, { transaction });
        }

        await transaction.commit();

        const result = await ReceiptNoteMain.findByPk(receiptNote.id, {
            include: [
                {
                    model: ReceiptNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: ReceiptNoteLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
                { model: Contact, as: 'contact' },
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
        const { page = 1, limit = 50, status, fiscalYear, branchId, contactId } = req.query;
        const where = {};

        if (status) where.status = status;
        if (fiscalYear) where.fiscalYear = fiscalYear;
        if (branchId) where.branchId = branchId;
        if (contactId) where.contactId = contactId;

        const records = await ReceiptNoteMain.findAndCountAll({
            where,
            limit: parseInt(limit),
            offset: (parseInt(page) - 1) * parseInt(limit),
            include: [
                { model: Contact, as: 'contact' },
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
        const record = await ReceiptNoteMain.findByPk(req.params.id, {
            include: [
                {
                    model: ReceiptNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                {
                    model: ReceiptNoteLineLedgers,
                    as: 'ledgerEntries',
                    include: [{ model: Ledger, as: 'ledger' }]
                },
                { model: Contact, as: 'contact' },
                { model: Branch, as: 'branch' },
                { model: User, as: 'creator' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Receipt Note not found' });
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

        const receiptNote = await ReceiptNoteMain.findByPk(req.params.id);
        if (!receiptNote) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Receipt Note not found' });
        }

        if (receiptNote.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Receipt Note' });
        }

        await receiptNote.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await ReceiptNoteLineItems.destroy({
                where: { mainId: receiptNote.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: receiptNote.id
                }));
                await ReceiptNoteLineItems.bulkCreate(items, { transaction });
            }
        }

        if (lineLedgers) {
            await ReceiptNoteLineLedgers.destroy({
                where: { mainId: receiptNote.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: receiptNote.id
                }));
                await ReceiptNoteLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        const updated = await ReceiptNoteMain.findByPk(receiptNote.id, {
            include: [
                {
                    model: ReceiptNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: ReceiptNoteLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
                { model: Contact, as: 'contact' },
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
        const receiptNote = await ReceiptNoteMain.findByPk(req.params.id);
        if (!receiptNote) {
            return res.status(404).json({ error: 'Receipt Note not found' });
        }

        await receiptNote.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Receipt Note cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
