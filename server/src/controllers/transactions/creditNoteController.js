const {
    CreditNoteMain,
    CreditNoteLineItems,
    CreditNoteLineLedgers,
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
const { STOCK_MOVEMENT_TYPES } = require('../../constants');

/**
 * Credit Note Controller
 * Handles CRUD operations for Credit Notes (Sales Returns)
 * Stock Impact: Increases inventory on creation (returns)
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        const creditNote = await CreditNoteMain.create(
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
                mainId: creditNote.id
            }));
            await CreditNoteLineItems.bulkCreate(items, { transaction });

            // Increase stock (customer returns)
            await stockService.updateStock(
                lineItems,
                STOCK_MOVEMENT_TYPES.RETURN_FROM_CUSTOMER,
                {
                    transaction,
                    voucherType: 'CREDIT_NOTE',
                    voucherId: creditNote.id,
                    voucherDate: creditNote.voucherDate
                }
            );
        }

        if (lineLedgers && lineLedgers.length > 0) {
            const ledgers = lineLedgers.map(ledger => ({
                ...ledger,
                mainId: creditNote.id
            }));
            await CreditNoteLineLedgers.bulkCreate(ledgers, { transaction });
        }

        await transaction.commit();

        const result = await CreditNoteMain.findByPk(creditNote.id, {
            include: [
                {
                    model: CreditNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: CreditNoteLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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
        const { page = 1, limit = 50, status, fiscalYear, branchId, contactId } = req.query;
        const where = {};

        if (status) where.status = status;
        if (fiscalYear) where.fiscalYear = fiscalYear;
        if (branchId) where.branchId = branchId;
        if (contactId) where.contactId = contactId;

        const records = await CreditNoteMain.findAndCountAll({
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
        const record = await CreditNoteMain.findByPk(req.params.id, {
            include: [
                {
                    model: CreditNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                {
                    model: CreditNoteLineLedgers,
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
            return res.status(404).json({ error: 'Credit Note not found' });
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

        const creditNote = await CreditNoteMain.findByPk(req.params.id);
        if (!creditNote) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Credit Note not found' });
        }

        if (creditNote.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Credit Note' });
        }

        await creditNote.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await CreditNoteLineItems.destroy({
                where: { mainId: creditNote.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: creditNote.id
                }));
                await CreditNoteLineItems.bulkCreate(items, { transaction });
            }
        }

        if (lineLedgers) {
            await CreditNoteLineLedgers.destroy({
                where: { mainId: creditNote.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: creditNote.id
                }));
                await CreditNoteLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        const updated = await CreditNoteMain.findByPk(creditNote.id, {
            include: [
                {
                    model: CreditNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: CreditNoteLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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
        const creditNote = await CreditNoteMain.findByPk(req.params.id);
        if (!creditNote) {
            return res.status(404).json({ error: 'Credit Note not found' });
        }

        await creditNote.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Credit Note cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
