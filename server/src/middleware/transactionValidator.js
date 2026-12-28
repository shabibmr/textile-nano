/**
 * Transaction Validation Middleware
 * Validates transaction data before processing
 */

const { FiscalYear, Branch } = require('../models');
const { TRANSACTION_STATUS } = require('../constants');

/**
 * Validate fiscal year is active
 */
const validateFiscalYear = async (req, res, next) => {
    const { fiscalYear } = req.body;

    if (!fiscalYear) {
        return res.status(400).json({ error: 'Fiscal year is required' });
    }

    try {
        const fy = await FiscalYear.findOne({
            where: { year: fiscalYear }
        });

        if (!fy) {
            return res.status(400).json({ error: 'Invalid fiscal year' });
        }

        if (!fy.isActive) {
            return res.status(400).json({ error: 'Fiscal year is not active' });
        }

        // Check if current date is within fiscal year
        const today = new Date();
        if (today < fy.startDate || today > fy.endDate) {
            return res.status(400).json({
                error: 'Current date is outside fiscal year period'
            });
        }

        req.fiscalYearData = fy;
        next();
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

/**
 * Validate branch exists
 */
const validateBranch = async (req, res, next) => {
    const { branchId } = req.body;

    if (!branchId) {
        return res.status(400).json({ error: 'Branch is required' });
    }

    try {
        const branch = await Branch.findByPk(branchId);

        if (!branch) {
            return res.status(400).json({ error: 'Invalid branch' });
        }

        if (!branch.isActive) {
            return res.status(400).json({ error: 'Branch is not active' });
        }

        req.branchData = branch;
        next();
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

/**
 * Validate line items have required fields
 */
const validateLineItems = (req, res, next) => {
    const { lineItems } = req.body;

    if (!lineItems || lineItems.length === 0) {
        return res.status(400).json({ error: 'At least one line item is required' });
    }

    const errors = [];

    lineItems.forEach((item, index) => {
        if (!item.itemId) {
            errors.push(`Line item ${index + 1}: Item is required`);
        }
        if (!item.quantity || item.quantity <= 0) {
            errors.push(`Line item ${index + 1}: Valid quantity is required`);
        }
        if (item.rate === undefined || item.rate < 0) {
            errors.push(`Line item ${index + 1}: Valid rate is required`);
        }
    });

    if (errors.length > 0) {
        return res.status(400).json({ error: 'Line item validation failed', errors });
    }

    next();
};

/**
 * Validate stock availability for outward transactions
 */
const validateStockAvailability = async (req, res, next) => {
    const { lineItems } = req.body;
    const stockService = require('../services/stockService');

    if (!lineItems || lineItems.length === 0) {
        return next();
    }

    try {
        const validation = await stockService.validateStockAvailability(lineItems);

        if (!validation.valid) {
            return res.status(400).json({
                error: stockService.refusalMessage(validation),
                stockErrors: validation.errors
            });
        }

        next();
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

/**
 * Validate voucher date
 */
const validateVoucherDate = (req, res, next) => {
    const { voucherDate } = req.body;

    if (!voucherDate) {
        return res.status(400).json({ error: 'Voucher date is required' });
    }

    const date = new Date(voucherDate);

    if (isNaN(date.getTime())) {
        return res.status(400).json({ error: 'Invalid voucher date' });
    }

    // Check if date is not in future
    const today = new Date();
    today.setHours(23, 59, 59, 999); // End of today

    if (date > today) {
        return res.status(400).json({ error: 'Voucher date cannot be in the future' });
    }

    req.voucherDateParsed = date;
    next();
};

/**
 * Validate transaction status
 */
const validateTransactionStatus = (req, res, next) => {
    const { status } = req.body;

    if (!status) {
        // Default to Draft if not provided
        req.body.status = TRANSACTION_STATUS.DRAFT;
        return next();
    }

    const validStatuses = Object.values(TRANSACTION_STATUS);

    if (!validStatuses.includes(status)) {
        return res.status(400).json({
            error: 'Invalid transaction status',
            validStatuses
        });
    }

    next();
};

/**
 * Combined validation for transaction creation
 */
const validateTransactionCreate = [
    validateVoucherDate,
    validateBranch,
    validateTransactionStatus
];

/**
 * Combined validation for transactions with line items
 */
const validateTransactionWithItems = [
    ...validateTransactionCreate,
    validateLineItems
];

module.exports = {
    validateFiscalYear,
    validateBranch,
    validateLineItems,
    validateStockAvailability,
    validateVoucherDate,
    validateTransactionStatus,
    validateTransactionCreate,
    validateTransactionWithItems
};
