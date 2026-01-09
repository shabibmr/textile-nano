/**
 * Account Types Enum
 * Based on comprehensive ERP schema Account_Types table
 * Used for classifying account groups in the chart of accounts
 */

const ACCOUNT_TYPES = {
    ASSETS: 'Assets',
    LIABILITIES: 'Liabilities',
    EQUITIES: 'Equities',
    INCOME: 'Income',
    EXPENSE: 'Expense'
};

// Array for validation
const ACCOUNT_TYPES_ARRAY = Object.values(ACCOUNT_TYPES);

module.exports = {
    ACCOUNT_TYPES,
    ACCOUNT_TYPES_ARRAY
};
