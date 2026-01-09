const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const TransactionItems = sequelize.define('TransactionItems', {
    transactionItemId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'transaction_item_id'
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
        comment: 'Type of transaction: SALES_INVOICE, PURCHASE_INVOICE, etc.'
    },
    itemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'item_id'
    },
    quantity: {
        type: DataTypes.DECIMAL(15, 4),
        allowNull: false
    },
    rate: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false
    },
    amount: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false
    },
    godownId: {
        type: DataTypes.INTEGER,
        field: 'godown_id'
    },
    batchId: {
        type: DataTypes.BIGINT,
        field: 'batch_id'
    },
    uomId: {
        type: DataTypes.INTEGER,
        field: 'uom_id'
    },
    narration: {
        type: DataTypes.TEXT
    },
    inOut: {
        type: DataTypes.STRING(3),
        field: 'in_out',
        comment: 'IN for stock increase, OUT for stock decrease'
    }
}, {
    tableName: 'transaction_items',
    timestamps: false,
    indexes: [
        {
            fields: ['transaction_id', 'transaction_type']
        },
        {
            fields: ['item_id']
        },
        {
            fields: ['godown_id']
        }
    ]
});

module.exports = TransactionItems;
