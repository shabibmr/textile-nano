const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const BillWiseRecord = sequelize.define('BillWiseRecord', {
    recordId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'record_id'
    },
    voucherId: {
        type: DataTypes.BIGINT,
        field: 'voucher_id'
    },
    refVoucherNo: {
        type: DataTypes.STRING(50),
        field: 'ref_voucher_no'
    },
    refVoucherDate: {
        type: DataTypes.DATEONLY,
        field: 'ref_voucher_date'
    },
    amount: {
        type: DataTypes.DECIMAL(15, 2)
    },
    dueDate: {
        type: DataTypes.DATEONLY,
        field: 'due_date'
    }
}, {
    tableName: 'bill_wise_records',
    timestamps: false
});

module.exports = BillWiseRecord;
