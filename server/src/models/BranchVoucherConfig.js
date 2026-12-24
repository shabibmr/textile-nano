const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const BranchVoucherConfig = sequelize.define('BranchVoucherConfig', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    branchId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'branch_id'
    },
    voucherName: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'voucher_name'
    },
    prefix: {
        type: DataTypes.STRING(10),
        allowNull: false,
        defaultValue: 'TWO'
    },
    lastNumber: {
        type: DataTypes.INTEGER,
        allowNull: false,
        defaultValue: 0,
        field: 'last_number'
    },
    numberPadding: {
        type: DataTypes.INTEGER,
        allowNull: false,
        defaultValue: 4,
        field: 'number_padding'
    }
}, {
    tableName: 'branch_voucher_configs',
    timestamps: false
});

module.exports = BranchVoucherConfig;
