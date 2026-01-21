// Stock Movement Type Constants
// Determines the direction and nature of stock movements

const STOCK_MOVEMENT_TYPES = {
    // Inward movements (increase stock)
    IN: 'IN',
    INWARD: 'INWARD',
    RECEIPT: 'RECEIPT',
    PURCHASE: 'PURCHASE',
    RETURN_FROM_CUSTOMER: 'RETURN_FROM_CUSTOMER', // Credit Note
    PRODUCTION_IN: 'PRODUCTION_IN', // Finished goods from production

    // Outward movements (decrease stock)
    OUT: 'OUT',
    OUTWARD: 'OUTWARD',
    ISSUE: 'ISSUE',
    SALE: 'SALE',
    RETURN_TO_VENDOR: 'RETURN_TO_VENDOR', // Debit Note
    PRODUCTION_OUT: 'PRODUCTION_OUT', // Raw materials consumed
    WASTAGE: 'WASTAGE',
    DAMAGE: 'DAMAGE',

    // Transfer movements (neutral - moves between locations)
    TRANSFER: 'TRANSFER',
    TRANSFER_IN: 'TRANSFER_IN',
    TRANSFER_OUT: 'TRANSFER_OUT',

    // Adjustments (can be +/-)
    ADJUSTMENT: 'ADJUSTMENT',
    ADJUSTMENT_IN: 'ADJUSTMENT_IN',
    ADJUSTMENT_OUT: 'ADJUSTMENT_OUT',

    // Opening stock
    OPENING: 'OPENING',
    OPENING_STOCK: 'OPENING_STOCK'
};

// Map voucher types to stock movement types
const VOUCHER_TO_STOCK_MOVEMENT = {
    // Sales - decrease stock
    SALES_VOUCHER: STOCK_MOVEMENT_TYPES.OUT,
    DELIVERY_NOTE: STOCK_MOVEMENT_TYPES.OUT,

    // Sales returns - increase stock
    CREDIT_NOTE: STOCK_MOVEMENT_TYPES.IN,

    // Purchase - increase stock
    PURCHASE_VOUCHER: STOCK_MOVEMENT_TYPES.IN,
    RECEIPT_NOTE: STOCK_MOVEMENT_TYPES.IN,

    // Purchase returns - decrease stock
    DEBIT_NOTE: STOCK_MOVEMENT_TYPES.OUT,

    // Stock management
    CURRENT_STOCK_ENTRY: STOCK_MOVEMENT_TYPES.OPENING,
    GODOWN_TRANSFER: STOCK_MOVEMENT_TYPES.TRANSFER,
    STOCK_JOURNAL: STOCK_MOVEMENT_TYPES.ADJUSTMENT,
    WASTAGE_ENTRY: STOCK_MOVEMENT_TYPES.OUT,
    STOCK_ISSUE_REQUEST: STOCK_MOVEMENT_TYPES.OUT,

    // Production
    WORK_ORDER: STOCK_MOVEMENT_TYPES.PRODUCTION_OUT // Consumes raw materials
};

// Calculate stock effect (+1 for increase, -1 for decrease, 0 for neutral)
const getStockEffect = (movementType) => {
    const increaseTypes = [
        STOCK_MOVEMENT_TYPES.IN,
        STOCK_MOVEMENT_TYPES.INWARD,
        STOCK_MOVEMENT_TYPES.RECEIPT,
        STOCK_MOVEMENT_TYPES.PURCHASE,
        STOCK_MOVEMENT_TYPES.RETURN_FROM_CUSTOMER,
        STOCK_MOVEMENT_TYPES.PRODUCTION_IN,
        STOCK_MOVEMENT_TYPES.TRANSFER_IN,
        STOCK_MOVEMENT_TYPES.ADJUSTMENT_IN,
        STOCK_MOVEMENT_TYPES.OPENING,
        STOCK_MOVEMENT_TYPES.OPENING_STOCK
    ];

    const decreaseTypes = [
        STOCK_MOVEMENT_TYPES.OUT,
        STOCK_MOVEMENT_TYPES.OUTWARD,
        STOCK_MOVEMENT_TYPES.ISSUE,
        STOCK_MOVEMENT_TYPES.SALE,
        STOCK_MOVEMENT_TYPES.RETURN_TO_VENDOR,
        STOCK_MOVEMENT_TYPES.PRODUCTION_OUT,
        STOCK_MOVEMENT_TYPES.WASTAGE,
        STOCK_MOVEMENT_TYPES.DAMAGE,
        STOCK_MOVEMENT_TYPES.TRANSFER_OUT,
        STOCK_MOVEMENT_TYPES.ADJUSTMENT_OUT
    ];

    if (increaseTypes.includes(movementType)) return 1;
    if (decreaseTypes.includes(movementType)) return -1;
    return 0; // Neutral (e.g., TRANSFER without direction)
};

module.exports = {
    STOCK_MOVEMENT_TYPES,
    VOUCHER_TO_STOCK_MOVEMENT,
    getStockEffect
};
