/**
 * Ledger Types Enum
 * Based on comprehensive ERP schema Ledger_Type table
 * Used for classifying ledger accounts
 */

const LEDGER_TYPES = {
    CUSTOMER: 'Customer',
    VENDOR: 'Vendor',
    SALARY: 'Salary'
};

// Array for validation
const LEDGER_TYPES_ARRAY = Object.values(LEDGER_TYPES);

module.exports = {
    LEDGER_TYPES,
    LEDGER_TYPES_ARRAY
};
