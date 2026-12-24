const {
    sequelize,
    BranchVoucherConfig,
    FiscalYear,
    Contact,
    Ledger,
    Item,
    SalesVoucherMain,
    PurchaseVoucherMain,
    TailorWorkOrder
} = require('../../models');

const VOUCHER_NAME = 'Tailor Work Order';

function fail(status, message) {
    const error = new Error(message);
    error.status = status;
    return error;
}

function money(value) {
    return Number(value);
}

function present(order) {
    const customerPrice = money(order.customerPrice);
    const stitchingRate = money(order.stitchingRate);
    return {
        id: order.id,
        voucher_no: order.voucherNo,
        status: order.status,
        branch_id: order.branchId,
        fiscal_year: order.fiscalYear,
        customer_contact_id: order.customerContactId,
        customer_ledger_id: order.customerLedgerId,
        tailor_contact_id: order.tailorContactId,
        tailor_ledger_id: order.tailorLedgerId,
        customer_price: customerPrice,
        stitching_rate: stitchingRate,
        expected_delivery: order.expectedDelivery,
        finished_item_id: order.finishedItemId,
        customer_amount_due: customerPrice,
        tailor_amount_due: stitchingRate,
        sales_voucher_id: order.salesVoucherId,
        purchase_voucher_id: order.purchaseVoucherId
    };
}

function requiredNumber(body, key) {
    const value = body[key];
    if (value === undefined || value === null || value === '') {
        throw fail(400, `${key} is required.`);
    }
    const number = Number(value);
    if (!Number.isFinite(number)) throw fail(400, `${key} is required.`);
    return number;
}

exports.create = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const branchId = requiredNumber(req.body, 'branch_id');
        const customerContactId = requiredNumber(req.body, 'customer_contact_id');
        const customerLedgerId = requiredNumber(req.body, 'customer_ledger_id');
        const tailorContactId = requiredNumber(req.body, 'tailor_contact_id');
        const tailorLedgerId = requiredNumber(req.body, 'tailor_ledger_id');
        const customerPrice = requiredNumber(req.body, 'customer_price');
        const stitchingRate = requiredNumber(req.body, 'stitching_rate');
        const finishedItemId = requiredNumber(req.body, 'finished_item_id');
        const expectedDelivery = req.body.expected_delivery;
        if (typeof expectedDelivery !== 'string' || !expectedDelivery) {
            throw fail(400, 'expected_delivery is required.');
        }
        if (Object.prototype.hasOwnProperty.call(req.body, 'quantity')) {
            throw fail(400, 'A tailor work order has no quantity.');
        }

        const fiscalYear = await FiscalYear.findOne({
            where: { isActive: true },
            transaction
        });
        if (!fiscalYear) throw fail(400, 'No active fiscal year.');

        const config = await BranchVoucherConfig.findOne({
            where: { branchId, voucherName: VOUCHER_NAME },
            transaction,
            lock: transaction.LOCK.UPDATE
        });
        if (!config) throw fail(400, 'No tailor work order voucher config for this branch.');

        const customer = await Contact.findByPk(customerContactId, { transaction });
        const tailor = await Contact.findByPk(tailorContactId, { transaction });
        if (!customer) throw fail(400, 'Customer was not found.');
        if (!tailor || !['Vendor', 'Both'].includes(tailor.contactType)) {
            throw fail(400, 'The tailor must be a vendor contact.');
        }

        const customerLedger = await Ledger.findByPk(customerLedgerId, { transaction });
        const tailorLedger = await Ledger.findByPk(tailorLedgerId, { transaction });
        if (!customerLedger || Number(customerLedger.contactId) !== customer.contactId) {
            throw fail(400, 'The customer ledger does not belong to the customer.');
        }
        if (!tailorLedger || Number(tailorLedger.contactId) !== tailor.contactId) {
            throw fail(400, 'The tailor ledger does not belong to the tailor.');
        }

        const item = await Item.findByPk(finishedItemId, { transaction });
        if (!item) throw fail(400, 'Finished item was not found.');

        const next = Number(config.lastNumber) + 1;
        const voucherNo = `${config.prefix}-${String(next).padStart(config.numberPadding, '0')}`;
        await config.update({ lastNumber: next }, { transaction });

        const today = new Date().toISOString().slice(0, 10);
        const createdBy = req.user.userId;
        const sales = await SalesVoucherMain.create({
            voucherNo: `${voucherNo}-S`,
            voucherDate: today,
            branchId,
            fiscalYear: fiscalYear.yearName,
            status: 'Approved',
            isCancelled: false,
            totalAmount: customerPrice,
            contactId: customer.contactId,
            ledgerId: customerLedger.ledgerId,
            createdBy
        }, { transaction });
        const purchase = await PurchaseVoucherMain.create({
            voucherNo: `${voucherNo}-P`,
            voucherDate: today,
            branchId,
            fiscalYear: fiscalYear.yearName,
            status: 'Approved',
            isCancelled: false,
            totalAmount: stitchingRate,
            contactId: tailor.contactId,
            ledgerId: tailorLedger.ledgerId,
            createdBy
        }, { transaction });
        const order = await TailorWorkOrder.create({
            voucherNo,
            branchId,
            fiscalYear: fiscalYear.yearName,
            customerContactId: customer.contactId,
            customerLedgerId: customerLedger.ledgerId,
            tailorContactId: tailor.contactId,
            tailorLedgerId: tailorLedger.ledgerId,
            customerPrice,
            stitchingRate,
            expectedDelivery,
            finishedItemId: item.itemId,
            status: 'Draft',
            salesVoucherId: sales.id,
            purchaseVoucherId: purchase.id,
            createdBy
        }, { transaction });

        await transaction.commit();
        res.status(201).send(present(order));
    } catch (error) {
        await transaction.rollback();
        res.status(error.status || 400).send({ error: error.message });
    }
};

exports.findAll = async (_req, res) => {
    try {
        const orders = await TailorWorkOrder.findAll({ order: [['id', 'ASC']] });
        res.send(orders.map(present));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const order = await TailorWorkOrder.findByPk(req.params.id);
        if (!order) return res.status(404).send({ error: 'Tailor work order not found' });
        res.send(present(order));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
