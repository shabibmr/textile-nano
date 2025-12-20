const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const ItemBatch = sequelize.define('ItemBatch', {
    batchId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'batch_id'
    },
    itemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'item_id'
    },
    batchNo: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'batch_no'
    },
    mfgDate: {
        type: DataTypes.DATEONLY,
        field: 'mfg_date'
    },
    expiryDate: {
        type: DataTypes.DATEONLY,
        field: 'expiry_date'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'item_batches',
    timestamps: false
});

module.exports = ItemBatch;
