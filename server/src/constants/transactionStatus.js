// Transaction Status Constants
// Lifecycle states for all transaction vouchers

const TRANSACTION_STATUS = {
    // Initial state - not yet finalized
    DRAFT: 'Draft',

    // Submitted for approval (optional workflow state)
    PENDING: 'Pending',

    // Approved but not yet posted to ledgers
    APPROVED: 'Approved',

    // Posted to accounting ledgers (finalized)
    POSTED: 'Posted',

    // Completed/Fulfilled (for orders)
    COMPLETED: 'Completed',

    // Partially completed (for orders with partial delivery/receipt)
    PARTIAL: 'Partial',

    // Cancelled/Voided
    CANCELLED: 'Cancelled',
    VOIDED: 'Voided',

    // Rejected (in approval workflow)
    REJECTED: 'Rejected',

    // On hold
    ON_HOLD: 'On Hold'
};

// Valid status transitions
const STATUS_TRANSITIONS = {
    [TRANSACTION_STATUS.DRAFT]: [
        TRANSACTION_STATUS.PENDING,
        TRANSACTION_STATUS.APPROVED,
        TRANSACTION_STATUS.POSTED,
        TRANSACTION_STATUS.CANCELLED
    ],
    [TRANSACTION_STATUS.PENDING]: [
        TRANSACTION_STATUS.APPROVED,
        TRANSACTION_STATUS.REJECTED,
        TRANSACTION_STATUS.CANCELLED
    ],
    [TRANSACTION_STATUS.APPROVED]: [
        TRANSACTION_STATUS.POSTED,
        TRANSACTION_STATUS.CANCELLED
    ],
    [TRANSACTION_STATUS.POSTED]: [
        TRANSACTION_STATUS.COMPLETED,
        TRANSACTION_STATUS.PARTIAL,
        TRANSACTION_STATUS.VOIDED
    ],
    [TRANSACTION_STATUS.PARTIAL]: [
        TRANSACTION_STATUS.COMPLETED,
        TRANSACTION_STATUS.CANCELLED
    ],
    [TRANSACTION_STATUS.REJECTED]: [
        TRANSACTION_STATUS.DRAFT
    ],
    [TRANSACTION_STATUS.ON_HOLD]: [
        TRANSACTION_STATUS.DRAFT,
        TRANSACTION_STATUS.CANCELLED
    ]
};

// Check if status transition is valid
const isValidTransition = (fromStatus, toStatus) => {
    if (!STATUS_TRANSITIONS[fromStatus]) return false;
    return STATUS_TRANSITIONS[fromStatus].includes(toStatus);
};

module.exports = {
    TRANSACTION_STATUS,
    STATUS_TRANSITIONS,
    isValidTransition
};
