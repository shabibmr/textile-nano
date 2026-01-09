const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const BatchesMain = sequelize.define('BatchesMain', {
    batchId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'batch_id'
    },
    batchNo: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'batch_no'
    },
    itemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'item_id'
    },
    manufacturingDate: {
        type: DataTypes.DATEONLY,
        field: 'manufacturing_date'
    },
    expiryDate: {
        type: DataTypes.DATEONLY,
        field: 'expiry_date'
    },
    quantity: {
        type: DataTypes.DECIMAL(15, 4),
        allowNull: false,
        defaultValue: 0
    },
    godownId: {
        type: DataTypes.INTEGER,
        field: 'godown_id'
    },
    mrp: {
        type: DataTypes.DECIMAL(15, 2)
    },
    costPrice: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'cost_price'
    },
    sellingPrice: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'selling_price'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        allowNull: false,
        defaultValue: true,
        field: 'is_active'
    },
    createdOn: {
        type: DataTypes.DATE,
        defaultValue: DataTypes.NOW,
        field: 'created_on'
    }
}, {
    tableName: 'batches_main',
    timestamps: false,
    indexes: [
        {
            fields: ['batch_no'],
            unique: true
        },
        {
            fields: ['item_id']
        },
        {
            fields: ['godown_id']
        }
    ]
});

module.exports = BatchesMain;
