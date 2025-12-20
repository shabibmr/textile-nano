const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const VoucherConfig = sequelize.define('VoucherConfig', {
    voucherTypeId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'voucher_type_id'
    },
    voucherName: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'voucher_name'
    },
    shortCode: {
        type: DataTypes.STRING(10),
        field: 'short_code'
    },
    numberSeriesPrefix: {
        type: DataTypes.STRING(10),
        field: 'number_series_prefix'
    },
    isInventoryAffecting: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_inventory_affecting'
    },
    isAccountingAffecting: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_accounting_affecting'
    },
    defaultPrintLayout: {
        type: DataTypes.STRING(100),
        field: 'default_print_layout'
    }
}, {
    tableName: 'voucher_config',
    timestamps: false
});

module.exports = VoucherConfig;
