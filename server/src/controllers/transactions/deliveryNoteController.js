const {
    DeliveryNoteMain,
    DeliveryNoteLineItems,
    DeliveryNoteLineLedgers,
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
 * Delivery Note Controller
 * Handles CRUD operations for Delivery Notes with stock impact
 * Stock Impact: Decreases inventory on creation
 */

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const { lineItems, lineLedgers, ...mainData } = req.body;

        const deliveryNote = await DeliveryNoteMain.create(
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
                mainId: deliveryNote.id
            }));
            await DeliveryNoteLineItems.bulkCreate(items, { transaction });
        }

        if (lineLedgers && lineLedgers.length > 0) {
            const ledgers = lineLedgers.map(ledger => ({
                ...ledger,
                mainId: deliveryNote.id
            }));
            await DeliveryNoteLineLedgers.bulkCreate(ledgers, { transaction });
        }

        await transaction.commit();

        const result = await DeliveryNoteMain.findByPk(deliveryNote.id, {
            include: [
                {
                    model: DeliveryNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: DeliveryNoteLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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

        const records = await DeliveryNoteMain.findAndCountAll({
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
        const record = await DeliveryNoteMain.findByPk(req.params.id, {
            include: [
                {
                    model: DeliveryNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                {
                    model: DeliveryNoteLineLedgers,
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
            return res.status(404).json({ error: 'Delivery Note not found' });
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

        const deliveryNote = await DeliveryNoteMain.findByPk(req.params.id);
        if (!deliveryNote) {
            await transaction.rollback();
            return res.status(404).json({ error: 'Delivery Note not found' });
        }

        if (deliveryNote.isCancelled) {
            await transaction.rollback();
            return res.status(400).json({ error: 'Cannot update cancelled Delivery Note' });
        }

        await deliveryNote.update(
            {
                ...mainData,
                modifiedBy: req.user?.id || mainData.modifiedBy,
                modifiedOn: new Date()
            },
            { transaction }
        );

        if (lineItems) {
            await DeliveryNoteLineItems.destroy({
                where: { mainId: deliveryNote.id },
                transaction
            });

            if (lineItems.length > 0) {
                const items = lineItems.map(item => ({
                    ...item,
                    mainId: deliveryNote.id
                }));
                await DeliveryNoteLineItems.bulkCreate(items, { transaction });
            }
        }

        if (lineLedgers) {
            await DeliveryNoteLineLedgers.destroy({
                where: { mainId: deliveryNote.id },
                transaction
            });

            if (lineLedgers.length > 0) {
                const ledgers = lineLedgers.map(ledger => ({
                    ...ledger,
                    mainId: deliveryNote.id
                }));
                await DeliveryNoteLineLedgers.bulkCreate(ledgers, { transaction });
            }
        }

        await transaction.commit();

        const updated = await DeliveryNoteMain.findByPk(deliveryNote.id, {
            include: [
                {
                    model: DeliveryNoteLineItems,
                    as: 'lineItems',
                    include: [
                        { model: Item, as: 'item' },
                        { model: Uom, as: 'uom' },
                        { model: Godown, as: 'godown' }
                    ]
                },
                { model: DeliveryNoteLineLedgers, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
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
        const deliveryNote = await DeliveryNoteMain.findByPk(req.params.id);
        if (!deliveryNote) {
            return res.status(404).json({ error: 'Delivery Note not found' });
        }

        await deliveryNote.update({
            isCancelled: true,
            status: 'Cancelled',
            modifiedBy: req.user?.id,
            modifiedOn: new Date()
        });

        res.json({ message: 'Delivery Note cancelled successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};
