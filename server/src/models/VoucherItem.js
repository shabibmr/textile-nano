const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const VoucherItem = sequelize.define('VoucherItem', {
    detailId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'detail_id'
    },
    voucherId: {
        type: DataTypes.BIGINT,
        field: 'voucher_id'
    },
    itemId: {
        type: DataTypes.INTEGER,
        field: 'item_id'
    },
    batchId: {
        type: DataTypes.BIGINT,
        field: 'batch_id'
    },
    godownId: {
        type: DataTypes.INTEGER,
        field: 'godown_id'
    },
    description: {
        type: DataTypes.TEXT
    },
    uomId: {
        type: DataTypes.INTEGER,
        field: 'uom_id'
    },
    quantity: {
        type: DataTypes.DECIMAL(15, 4)
    },
    rate: {
        type: DataTypes.DECIMAL(15, 2)
    },
    discountPercent: {
        type: DataTypes.DECIMAL(5, 2),
        field: 'discount_percent'
    },
    discountAmount: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'discount_amount'
    },
    taxId: {
        type: DataTypes.INTEGER,
        field: 'tax_id'
    },
    taxPercent: {
        type: DataTypes.DECIMAL(5, 2),
        field: 'tax_percent'
    },
    taxAmount: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'tax_amount'
    },
    netAmount: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'net_amount'
    }
}, {
    tableName: 'voucher_items',
    timestamps: false
});

module.exports = VoucherItem;
