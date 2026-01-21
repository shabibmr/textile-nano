const {
    DebitNoteMain,
    DebitNoteLineItems,
    DebitNoteLineLedgers,
    Item,
    Contact,
    Ledger,
    Branch,
    User,
    Uom,
    sequelize
} = require('../../models');
const stockService = require('../../services/stockService');
const { STOCK_MOVEMENT_TYPES } = require('../../constants');

/**
 * Debit Note Controller
 * Handles CRUD operations for Debit Notes (Purchase Returns)
 * Stock Impact: Decreases inventory on creation (returns to vendor)
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        const debitNote = await DebitNoteMain.create(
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
                mainId: debitNote.id
            }));
            await DebitNoteLineItems.bulkCreate(items, { transaction });

            // Decrease stock (purchase returns to vendor)
            await stockService.updateStock(
                lineItems,
                STOCK_MOVEMENT_TYPES.RETURN_TO_VENDOR,
                {
                    transaction,
                    voucherType: 'DEBIT_NOTE',
                    voucherId: debitNote.id,
                    voucherDate: debitNote.voucherDate
                }
            );
        }

        if (lineLedgers && lineLedgers.length > 0) {
            const ledgers = lineLedgers.map(ledger => ({
                ...ledger,
                mainId: debitNote.id
            }));
            await DebitNoteLineLedgers.bulkCreate(ledgers, { transaction });
        }

        await transaction.commit();

        const result = await DebitNoteMain.findByPk(debitNote.id, {
            include: [
                {
                    model: DebitNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: DebitNoteLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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

        const records = await DebitNoteMain.findAndCountAll({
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
        const record = await DebitNoteMain.findByPk(req.params.id, {
            include: [
                {
                    model: DebitNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                {
                    model: DebitNoteLineLedgers,
                    as: 'ledgerEntries',
                    include: [{ model: Ledger, as: 'ledger' }]
                },
                { model: Contact, as: 'contact' },
                { model: Branch, as: 'branch' },
                { model: User, as: 'creator' }
            ]
        });

        if (!record) {
            return res.status(404).json({ error: 'Debit Note not found' });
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

        const debitNote = await DebitNoteMain.findByPk(req.params.id);
        if (!debitNote) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Debit Note not found' });
        }

        if (debitNote.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Debit Note' });
        }

        await debitNote.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await DebitNoteLineItems.destroy({
                where: { mainId: debitNote.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: debitNote.id
                }));
                await DebitNoteLineItems.bulkCreate(items, { transaction });
            }
        }

        if (lineLedgers) {
            await DebitNoteLineLedgers.destroy({
                where: { mainId: debitNote.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: debitNote.id
                }));
                await DebitNoteLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        const updated = await DebitNoteMain.findByPk(debitNote.id, {
            include: [
                {
                    model: DebitNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' }
                    ]
                },
                { model: DebitNoteLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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
        const debitNote = await DebitNoteMain.findByPk(req.params.id);
        if (!debitNote) {
            return res.status(404).json({ error: 'Debit Note not found' });
        }

        await debitNote.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Debit Note cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
