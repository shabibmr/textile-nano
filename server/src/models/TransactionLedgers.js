const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const TransactionLedgers = sequelize.define('TransactionLedgers', {
    transactionLedgerId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'transaction_ledger_id'
    },
    transactionId: {
        type: DataTypes.BIGINT,
        allowNull: false,
        field: 'transaction_id'
    },
    transactionType: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'transaction_type',
        comment: 'Type of transaction: SALES_INVOICE, PAYMENT_VOUCHER, etc.'
    },
    ledgerId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'ledger_id'
    },
    debitAmount: {
        type: DataTypes.DECIMAL(15, 2),
        defaultValue: 0,
        field: 'debit_amount'
    },
    creditAmount: {
        type: DataTypes.DECIMAL(15, 2),
        defaultValue: 0,
        field: 'credit_amount'
    },
    narration: {
        type: DataTypes.TEXT
    },
    voucherDate: {
        type: DataTypes.DATEONLY,
        allowNull: false,
        field: 'voucher_date'
    },
    voucherNo: {
        type: DataTypes.STRING(50),
        field: 'voucher_no'
    }
}, {
    tableName: 'transaction_ledgers',
    timestamps: false,
    indexes: [
        {
            fields: ['transaction_id', 'transaction_type']
        },
        {
            fields: ['ledger_id']
        },
        {
            fields: ['voucher_date']
        }
    ]
});

module.exports = TransactionLedgers;
