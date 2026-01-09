const { DataTypes } = require('sequelize');
const sequelize = require('../../config/database');

const SalesVoucherLineItems = sequelize.define('SalesVoucherLineItems', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    mainId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'main_id'
    },
    itemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'item_id'
    },
    description: {
        type: DataTypes.TEXT
    },
    uomId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'uom_id'
    },
    quantity: {
        type: DataTypes.DECIMAL(15, 4),
        allowNull: false
    },
    rate: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false
    },
    grossAmount: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false,
        field: 'gross_amount'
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
        allowNull: false,
        field: 'net_amount'
    },
    godownId: {
        type: DataTypes.INTEGER,
        field: 'godown_id'
    },
    batchNo: {
        type: DataTypes.STRING(50),
        field: 'batch_no'
    }
}, {
    tableName: 'SALES_VOUCHER_Line_Items',
    timestamps: false
});

module.exports = SalesVoucherLineItems;
