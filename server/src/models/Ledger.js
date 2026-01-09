const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Ledger = sequelize.define('Ledger', {
    ledgerId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'ledger_id'
    },
    ledgerName: {
        type: DataTypes.STRING(150),
        allowNull: false,
        field: 'ledger_name'
    },
    groupId: {
        type: DataTypes.INTEGER,
        field: 'group_id'
    },
    contactId: {
        type: DataTypes.INTEGER,
        field: 'contact_id'
    },
    ledgerType: {
        type: DataTypes.STRING(20),
        validate: {
            isIn: [['Customer', 'Vendor', 'Salary']]
        },
        field: 'ledger_type'
    },
    openingBalanceValue: {
        type: DataTypes.DECIMAL(15, 2),
        defaultValue: 0.00,
        field: 'opening_balance_value'
    },
    openingBalanceType: {
        type: DataTypes.STRING(2),
        validate: {
            isIn: [['Dr', 'Cr']]
        },
        field: 'opening_balance_type'
    },
    openingBalanceDate: {
        type: DataTypes.DATEONLY,
        field: 'opening_balance_date'
    },
    isBankAccount: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_bank_account'
    },
    isCashAccount: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_cash_account'
    },
    transactionRecord: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'transaction_record'
    },
    billwiseRecords: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'billwise_records'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'ledgers',
    createdAt: 'created_at',
    updatedAt: false
});

module.exports = Ledger;
