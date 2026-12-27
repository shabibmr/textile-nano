const accountingService = require('../../services/accountingService');
const {
    sequelize,
    BranchVoucherConfig,
    FiscalYear,
    Contact,
    Ledger,
    Item,
    Uom,
    SalesVoucherMain,
    PurchaseVoucherMain,
    ReceiptVoucherMain,
    ReceiptVoucherLineLedgers,
    PaymentVoucherMain,
    PaymentVoucherLineLedgers,
    TailorWorkOrder,
    TailorWorkOrderMeasurement,
    TailorWorkOrderMaterial,
    TailorWorkOrderReceipt,
    TailorWorkOrderPayment,
    MeasurementPoint,
    CustomerMeasurement
} = require('../../models');

const VOUCHER_NAME = 'Tailor Work Order';
const FORWARD = { Draft: 'Started', Started: 'Completed', Completed: 'Delivered' };
const OPEN = new Set(['Draft', 'Started', 'Completed']);
const PARTY_KEYS = [
    'customer_contact_id',
    'customer_ledger_id',
    'tailor_contact_id',
    'tailor_ledger_id',
    'customer_price',
    'stitching_rate'
];

function fail(status, message) {
    const error = new Error(message);
    error.status = status;
    return error;
}

function money(value) {
    return Math.round(Number(value) * 100) / 100;
}

function hasOwn(body, key) {
    return Object.prototype.hasOwnProperty.call(body, key);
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

function isCashOrBank(ledger) {
    if (!ledger) return false;
    return [ledger.isCashAccount, ledger.isBankAccount].some((flag) => flag === true || flag === 1);
}

function presentMoney(voucher) {
    return {
        voucher_no: voucher.voucherNo,
        date: voucher.voucherDate,
        amount: money(voucher.totalAmount),
        is_cancelled: Boolean(voucher.isCancelled)
    };
}

async function presentOrder(order) {
    const customerPrice = money(order.customerPrice);
    const stitchingRate = money(order.stitchingRate);
    const measurements = await TailorWorkOrderMeasurement.findAll({
        where: { orderId: order.id },
        include: [{ model: MeasurementPoint, as: 'point' }],
        order: [['id', 'ASC']]
    });
    const materials = await TailorWorkOrderMaterial.findAll({
        where: { orderId: order.id },
        order: [['id', 'ASC']]
    });
    const receiptLinks = await TailorWorkOrderReceipt.findAll({
        where: { orderId: order.id },
        include: [{ model: ReceiptVoucherMain, as: 'receipt' }],
        order: [['id', 'ASC']]
    });
    const paymentLinks = await TailorWorkOrderPayment.findAll({
        where: { orderId: order.id },
        include: [{ model: PaymentVoucherMain, as: 'payment' }],
        order: [['id', 'ASC']]
    });
    const advances = receiptLinks
        .filter((link) => link.receipt && !link.receipt.isCancelled)
        .reduce((sum, link) => sum + Number(link.receipt.totalAmount), 0);
    const payments = paymentLinks
        .filter((link) => link.payment && !link.payment.isCancelled)
        .reduce((sum, link) => sum + Number(link.payment.totalAmount), 0);
    const source = order.customerMeasurementId
        ? await CustomerMeasurement.findByPk(order.customerMeasurementId)
        : null;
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
        customer_amount_due: money(customerPrice - advances),
        tailor_amount_due: money(stitchingRate - payments),
        sales_voucher_id: order.salesVoucherId,
        purchase_voucher_id: order.purchaseVoucherId,
        receipt_voucher_ids: receiptLinks.map((link) => link.receiptVoucherId),
        payment_voucher_ids: paymentLinks.map((link) => link.paymentVoucherId),
        advances: receiptLinks.filter((link) => link.receipt).map((link) => presentMoney(link.receipt)),
        tailor_payments: paymentLinks.filter((link) => link.payment).map((link) => presentMoney(link.payment)),
        measurements: measurements.map((row) => ({
            point_id: row.pointId,
            point_name: row.point ? row.point.pointName : null,
            length: money(row.measuredLength)
        })),
        raw_materials: materials.map((row) => ({
            item_id: row.itemId,
            uom_id: row.uomId,
            quantity: Number(row.quantity)
        })),
        // Saved records are never edited, so this is what the order was created from.
        measurement_source: source && {
            id: source.revisionUid,
            measured_on: source.createdOn,
            notes: source.notes,
            style: JSON.parse(source.style),
            stitching: JSON.parse(source.stitching)
        }
    };
}

// Answers after a commit. A failed read-back must not look like a failed save,
// or the caller would send the same order or payment again.
async function sendOrder(res, order, status = 200) {
    let body;
    try {
        body = await presentOrder(order);
    } catch (error) {
        console.error(`Tailor work order ${order.id} was saved but could not be read back: ${error.message}`);
        body = { id: order.id, voucher_no: order.voucherNo };
    }
    res.status(status).send(body);
}

// Fills an order from the customer's latest saved measurements, matching each
// item measurement point to a saved field by name. Orders record inches.
async function savedMeasurements(chosen, contactId, points, transaction) {
    const latest = chosen || await CustomerMeasurement.findOne({
        where: { contactId },
        order: [['id', 'DESC']],
        transaction
    });
    if (!latest) throw fail(400, 'Create requires one length for every measurement point on the item.');
    const name = (text) => String(text).trim().toLowerCase();
    const saved = new Map(JSON.parse(latest.fieldValues).map((row) => [name(row.label), row.micrometres]));
    const missing = points.filter((point) => !saved.has(name(point.pointName)));
    if (missing.length > 0) {
        throw fail(400, `No saved measurement for: ${missing.map((point) => point.pointName.trim()).join(', ')}.`);
    }
    return {
        id: latest.id,
        rows: points.map((point) => ({
            point_id: point.pointId,
            length: (saved.get(name(point.pointName)) / 25400).toFixed(2)
        }))
    };
}

async function replaceMeasurements(order, rows, transaction, creating) {
    const points = await MeasurementPoint.findAll({
        where: { itemId: order.finishedItemId },
        transaction
    });
    const existing = await TailorWorkOrderMeasurement.findAll({
        where: { orderId: order.id },
        transaction
    });
    const original = new Set(existing.map((row) => row.pointId));
    if (!Array.isArray(rows)) throw fail(400, 'measurements must be a list.');
    const parsed = rows.map((row) => {
        const pointId = Number(row.point_id);
        const length = Number(row.length);
        if (!Number.isFinite(pointId) || !Number.isFinite(length)) {
            throw fail(400, 'Each measurement needs a point and a length.');
        }
        return { pointId, length };
    });
    if (new Set(parsed.map((row) => row.pointId)).size !== parsed.length) {
        throw fail(400, 'Each measurement point can be recorded once.');
    }
    if (creating) {
        const expected = points.map((point) => point.pointId).sort((a, b) => a - b);
        const got = parsed.map((row) => row.pointId).sort((a, b) => a - b);
        const same = expected.length === got.length && expected.every((id, index) => id === got[index]);
        if (!same) {
            throw fail(400, 'Create requires one length for every measurement point on the item.');
        }
    } else {
        const got = new Set(parsed.map((row) => row.pointId));
        for (const pointId of original) {
            if (!got.has(pointId)) {
                throw fail(400, 'An edit cannot drop a measurement captured when the order was created.');
            }
        }
        for (const pointId of got) {
            if (!original.has(pointId)) {
                throw fail(400, 'An edit keeps the measurements captured when the order was created.');
            }
        }
    }
    await TailorWorkOrderMeasurement.destroy({ where: { orderId: order.id }, transaction });
    if (parsed.length === 0) return;
    await TailorWorkOrderMeasurement.bulkCreate(parsed.map((row) => ({
        orderId: order.id,
        pointId: row.pointId,
        measuredLength: row.length
    })), { transaction });
}

async function replaceMaterials(order, rows, transaction) {
    if (!Array.isArray(rows)) throw fail(400, 'raw_materials must be a list.');
    const parsed = [];
    for (const row of rows) {
        const itemId = Number(row.item_id);
        const uomId = Number(row.uom_id);
        const quantity = Number(row.quantity);
        if (!Number.isFinite(itemId) || !Number.isFinite(uomId) || !Number.isFinite(quantity)) {
            throw fail(400, 'Each raw material needs an item, a unit, and a quantity.');
        }
        const item = await Item.findByPk(itemId, { transaction });
        const uom = await Uom.findByPk(uomId, { transaction });
        if (!item || !uom) throw fail(400, 'Each raw material needs an item, a unit, and a quantity.');
        parsed.push({ orderId: order.id, itemId, uomId, quantity });
    }
    await TailorWorkOrderMaterial.destroy({ where: { orderId: order.id }, transaction });
    if (parsed.length > 0) await TailorWorkOrderMaterial.bulkCreate(parsed, { transaction });
}

async function rewritePostedVouchers(order, userId, transaction) {
    const sales = await SalesVoucherMain.findByPk(order.salesVoucherId, { transaction });
    const purchase = await PurchaseVoucherMain.findByPk(order.purchaseVoucherId, { transaction });
    if (!sales || !purchase) throw fail(400, 'The posted vouchers for this order were not found.');
    const modifiedOn = new Date();
    await sales.update({
        contactId: order.customerContactId,
        ledgerId: order.customerLedgerId,
        totalAmount: order.customerPrice,
        modifiedBy: userId,
        modifiedOn
    }, { transaction });
    await purchase.update({
        contactId: order.tailorContactId,
        ledgerId: order.tailorLedgerId,
        totalAmount: order.stitchingRate,
        modifiedBy: userId,
        modifiedOn
    }, { transaction });
}

async function applyParties(order, body, userId, transaction) {
    const customerContactId = hasOwn(body, 'customer_contact_id')
        ? requiredNumber(body, 'customer_contact_id')
        : order.customerContactId;
    const customerLedgerId = hasOwn(body, 'customer_ledger_id')
        ? requiredNumber(body, 'customer_ledger_id')
        : order.customerLedgerId;
    const tailorContactId = hasOwn(body, 'tailor_contact_id')
        ? requiredNumber(body, 'tailor_contact_id')
        : order.tailorContactId;
    const tailorLedgerId = hasOwn(body, 'tailor_ledger_id')
        ? requiredNumber(body, 'tailor_ledger_id')
        : order.tailorLedgerId;
    const customerPrice = hasOwn(body, 'customer_price')
        ? requiredNumber(body, 'customer_price')
        : Number(order.customerPrice);
    const stitchingRate = hasOwn(body, 'stitching_rate')
        ? requiredNumber(body, 'stitching_rate')
        : Number(order.stitchingRate);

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
    // A saved measurement belongs to one customer.
    if (customer.contactId !== order.customerContactId) order.customerMeasurementId = null;
    await order.update({
        customerContactId: customer.contactId,
        customerLedgerId: customerLedger.ledgerId,
        tailorContactId: tailor.contactId,
        tailorLedgerId: tailorLedger.ledgerId,
        customerPrice,
        stitchingRate
    }, { transaction });
    await rewritePostedVouchers(order, userId, transaction);
}

async function readCashLedger(body, transaction) {
    const cashLedgerId = requiredNumber(body, 'cash_ledger_id');
    const cashLedger = await Ledger.findByPk(cashLedgerId, { transaction });
    if (!isCashOrBank(cashLedger)) {
        throw fail(400, 'The cash or bank ledger must be a cash or bank account.');
    }
    const amount = requiredNumber(body, 'amount');
    if (amount <= 0) throw fail(400, 'amount is required.');
    const date = body.date;
    if (typeof date !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
        throw fail(400, 'date is required.');
    }
    const voucherNo = typeof body.voucher_number === 'string' ? body.voucher_number.trim() : '';
    if (!voucherNo) throw fail(400, 'voucher_number is required.');
    return { cashLedger, amount, date, voucherNo };
}

async function postPartyMoney(kind, order, moneyArgs, userId, transaction) {
    const Model = kind === 'receipt' ? ReceiptVoucherMain : PaymentVoucherMain;
    const Line = kind === 'receipt' ? ReceiptVoucherLineLedgers : PaymentVoucherLineLedgers;
    const Link = kind === 'receipt' ? TailorWorkOrderReceipt : TailorWorkOrderPayment;
    const partyLedgerId = kind === 'receipt' ? order.customerLedgerId : order.tailorLedgerId;
    const contactId = kind === 'receipt' ? order.customerContactId : order.tailorContactId;
    const voucher = await Model.create({
        voucherNo: moneyArgs.voucherNo,
        voucherDate: moneyArgs.date,
        branchId: order.branchId,
        fiscalYear: order.fiscalYear,
        status: 'Approved',
        isCancelled: false,
        totalAmount: moneyArgs.amount,
        contactId,
        ledgerId: partyLedgerId,
        createdBy: userId
    }, { transaction });
    const lines = kind === 'receipt'
        ? [
            { mainId: voucher.id, ledgerId: moneyArgs.cashLedger.ledgerId, debitAmount: moneyArgs.amount, creditAmount: 0 },
            { mainId: voucher.id, ledgerId: partyLedgerId, debitAmount: 0, creditAmount: moneyArgs.amount }
        ]
        : [
            { mainId: voucher.id, ledgerId: partyLedgerId, debitAmount: moneyArgs.amount, creditAmount: 0 },
            { mainId: voucher.id, ledgerId: moneyArgs.cashLedger.ledgerId, debitAmount: 0, creditAmount: moneyArgs.amount }
        ];
    await Line.bulkCreate(lines, { transaction });
    await accountingService.postVoucherLedgers(
        voucher,
        lines,
        kind === 'receipt' ? 'RECEIPT_VOUCHER' : 'PAYMENT_VOUCHER',
        { transaction }
    );
    await Link.create(kind === 'receipt'
        ? { orderId: order.id, receiptVoucherId: voucher.id }
        : { orderId: order.id, paymentVoucherId: voucher.id }, { transaction });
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
        if (hasOwn(req.body, 'quantity')) {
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

        let chosen = null;
        if (hasOwn(req.body, 'customer_measurement_id')) {
            chosen = await CustomerMeasurement.findOne({
                where: { revisionUid: String(req.body.customer_measurement_id), contactId: customer.contactId },
                transaction
            });
            if (!chosen) throw fail(400, 'The saved measurement does not belong to the customer.');
            await order.update({ customerMeasurementId: chosen.id }, { transaction });
        }

        const points = await MeasurementPoint.findAll({
            where: { itemId: item.itemId },
            transaction
        });
        if (points.length === 0) {
            if (hasOwn(req.body, 'measurements') && req.body.measurements?.length) {
                throw fail(400, 'This item has no measurement points.');
            }
        } else {
            let rows = req.body.measurements;
            if (!hasOwn(req.body, 'measurements')) {
                const saved = await savedMeasurements(chosen, customer.contactId, points, transaction);
                await order.update({ customerMeasurementId: saved.id }, { transaction });
                rows = saved.rows;
            }
            await replaceMeasurements(order, rows, transaction, true);
        }
        if (hasOwn(req.body, 'raw_materials')) {
            await replaceMaterials(order, req.body.raw_materials, transaction);
        }

        await transaction.commit();
        await sendOrder(res, order, 201);
    } catch (error) {
        await transaction.rollback();
        res.status(error.status || 400).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const order = await TailorWorkOrder.findByPk(req.params.id, {
            transaction,
            lock: transaction.LOCK.UPDATE
        });
        if (!order) throw fail(404, 'Tailor work order not found');
        const closed = order.status === 'Delivered' || order.status === 'Cancelled';
        const partyChange = PARTY_KEYS.some((key) => hasOwn(req.body, key));
        const lineChange = hasOwn(req.body, 'measurements') || hasOwn(req.body, 'raw_materials');
        if (closed && (partyChange || lineChange)) {
            throw fail(400, 'A delivered or cancelled tailor work order cannot be changed.');
        }
        if (partyChange) await applyParties(order, req.body, req.user.userId, transaction);
        if (hasOwn(req.body, 'measurements')) {
            await replaceMeasurements(order, req.body.measurements, transaction, false);
        }
        if (hasOwn(req.body, 'raw_materials')) {
            await replaceMaterials(order, req.body.raw_materials, transaction);
        }
        await transaction.commit();
        await sendOrder(res, order);
    } catch (error) {
        await transaction.rollback();
        res.status(error.status || 400).send({ error: error.message });
    }
};

exports.changeStatus = async (req, res) => {
    const transaction = await sequelize.transaction();
    try {
        const order = await TailorWorkOrder.findByPk(req.params.id, {
            transaction,
            lock: transaction.LOCK.UPDATE
        });
        if (!order) throw fail(404, 'Tailor work order not found');
        const next = req.body.status;
        if (next === 'Cancelled') {
            if (!OPEN.has(order.status)) {
                throw fail(400, 'A delivered tailor work order cannot be cancelled.');
            }
            await order.update({ status: 'Cancelled', isCancelled: true }, { transaction });
            await SalesVoucherMain.update(
                { isCancelled: true, status: 'Cancelled' },
                { where: { id: order.salesVoucherId }, transaction }
            );
            await PurchaseVoucherMain.update(
                { isCancelled: true, status: 'Cancelled' },
                { where: { id: order.purchaseVoucherId }, transaction }
            );
        } else if (FORWARD[order.status] === next) {
            await order.update({ status: next }, { transaction });
        } else {
            throw fail(400, 'That status move is not allowed.');
        }
        await transaction.commit();
        await sendOrder(res, order);
    } catch (error) {
        await transaction.rollback();
        res.status(error.status || 400).send({ error: error.message });
    }
};

async function addMoney(kind, req, res) {
    const transaction = await sequelize.transaction();
    try {
        const order = await TailorWorkOrder.findByPk(req.params.id, {
            transaction,
            lock: transaction.LOCK.UPDATE
        });
        if (!order) throw fail(404, 'Tailor work order not found');
        if (!['Draft', 'Started', 'Completed', 'Delivered'].includes(order.status)) {
            throw fail(400, 'A cancelled tailor work order cannot take an advance or a tailor payment.');
        }
        const moneyArgs = await readCashLedger(req.body, transaction);
        await postPartyMoney(kind, order, moneyArgs, req.user.userId, transaction);
        await transaction.commit();
        await sendOrder(res, order, 201);
    } catch (error) {
        await transaction.rollback();
        res.status(error.status || 400).send({ error: error.message });
    }
}

exports.addAdvance = (req, res) => addMoney('receipt', req, res);
exports.addTailorPayment = (req, res) => addMoney('payment', req, res);

exports.findAll = async (_req, res) => {
    try {
        const orders = await TailorWorkOrder.findAll({ order: [['id', 'ASC']] });
        res.send(await Promise.all(orders.map(presentOrder)));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const order = await TailorWorkOrder.findByPk(req.params.id);
        if (!order) return res.status(404).send({ error: 'Tailor work order not found' });
        res.send(await presentOrder(order));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
