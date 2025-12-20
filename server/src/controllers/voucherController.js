const {
    Voucher, VoucherItem, VoucherLedger, VoucherShippingDetail, VoucherPaymentDetail,
    VoucherConfig, FiscalYear, Contact, Item, Ledger, sequelize
} = require('../models');

exports.create = async (req, res) => {
    const t = await sequelize.transaction();
    try {
        const { items, ledgerEntries, shippingDetail, paymentDetail, ...voucherData } = req.body;

        const voucher = await Voucher.create(voucherData, { transaction: t });

        if (items && items.length > 0) {
            const voucherItems = items.map(item => ({
                ...item,
                voucherId: voucher.voucherId
            }));
            await VoucherItem.bulkCreate(voucherItems, { transaction: t });
        }

        if (ledgerEntries && ledgerEntries.length > 0) {
            const ledgers = ledgerEntries.map(entry => ({
                ...entry,
                voucherId: voucher.voucherId
            }));
            await VoucherLedger.bulkCreate(ledgers, { transaction: t });
        }

        if (shippingDetail) {
            await VoucherShippingDetail.create({
                ...shippingDetail,
                voucherId: voucher.voucherId
            }, { transaction: t });
        }

        if (paymentDetail) {
            await VoucherPaymentDetail.create({
                ...paymentDetail,
                voucherId: voucher.voucherId
            }, { transaction: t });
        }

        await t.commit();

        const fullVoucher = await Voucher.findByPk(voucher.voucherId, {
            include: [
                { model: VoucherConfig, as: 'voucherType' },
                { model: FiscalYear, as: 'fiscalYear' },
                { model: Contact, as: 'contact' },
                { model: VoucherItem, as: 'items', include: [{ model: Item, as: 'item' }] },
                { model: VoucherLedger, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
                { model: VoucherShippingDetail, as: 'shippingDetail' },
                { model: VoucherPaymentDetail, as: 'paymentDetail' }
            ]
        });

        res.status(201).send(fullVoucher);
    } catch (error) {
        await t.rollback();
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const { voucherTypeId, fiscalYearId, status } = req.query;
        const where = {};

        if (voucherTypeId) where.voucherTypeId = voucherTypeId;
        if (fiscalYearId) where.fiscalYearId = fiscalYearId;
        if (status) where.status = status;

        const vouchers = await Voucher.findAll({
            where,
            include: [
                { model: VoucherConfig, as: 'voucherType' },
                { model: Contact, as: 'contact' }
            ],
            order: [['voucherDate', 'DESC']]
        });
        res.send(vouchers);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const voucher = await Voucher.findByPk(req.params.id, {
            include: [
                { model: VoucherConfig, as: 'voucherType' },
                { model: FiscalYear, as: 'fiscalYear' },
                { model: Contact, as: 'contact' },
                { model: VoucherItem, as: 'items', include: [{ model: Item, as: 'item' }] },
                { model: VoucherLedger, as: 'ledgerEntries', include: [{ model: Ledger, as: 'ledger' }] },
                { model: VoucherShippingDetail, as: 'shippingDetail' },
                { model: VoucherPaymentDetail, as: 'paymentDetail' }
            ]
        });
        if (!voucher) return res.status(404).send({ error: 'Voucher not found' });
        res.send(voucher);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    const t = await sequelize.transaction();
    try {
        const { items, ledgerEntries, shippingDetail, paymentDetail, ...voucherData } = req.body;

        const voucher = await Voucher.findByPk(req.params.id);
        if (!voucher) return res.status(404).send({ error: 'Voucher not found' });

        await voucher.update(voucherData, { transaction: t });

        if (items) {
            await VoucherItem.destroy({ where: { voucherId: voucher.voucherId }, transaction: t });
            const voucherItems = items.map(item => ({
                ...item,
                voucherId: voucher.voucherId
            }));
            await VoucherItem.bulkCreate(voucherItems, { transaction: t });
        }

        if (ledgerEntries) {
            await VoucherLedger.destroy({ where: { voucherId: voucher.voucherId }, transaction: t });
            const ledgers = ledgerEntries.map(entry => ({
                ...entry,
                voucherId: voucher.voucherId
            }));
            await VoucherLedger.bulkCreate(ledgers, { transaction: t });
        }

        await t.commit();

        const updatedVoucher = await Voucher.findByPk(voucher.voucherId, {
            include: [
                { model: VoucherConfig, as: 'voucherType' },
                { model: VoucherItem, as: 'items', include: [{ model: Item, as: 'item' }] },
                { model: VoucherLedger, as: 'ledgerEntries' }
            ]
        });

        res.send(updatedVoucher);
    } catch (error) {
        await t.rollback();
        res.status(400).send({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const deleted = await Voucher.destroy({
            where: { voucherId: req.params.id }
        });
        if (!deleted) return res.status(404).send({ error: 'Voucher not found' });
        res.send({ message: 'Voucher deleted successfully' });
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.approveVoucher = async (req, res) => {
    try {
        const voucher = await Voucher.findByPk(req.params.id);
        if (!voucher) return res.status(404).send({ error: 'Voucher not found' });

        await voucher.update({ status: 'Approved' });
        res.send(voucher);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.cancelVoucher = async (req, res) => {
    try {
        const voucher = await Voucher.findByPk(req.params.id);
        if (!voucher) return res.status(404).send({ error: 'Voucher not found' });

        await voucher.update({ status: 'Cancelled' });
        res.send(voucher);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};
