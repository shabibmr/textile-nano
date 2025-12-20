const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const VoucherPaymentDetail = sequelize.define('VoucherPaymentDetail', {
    paymentDetailId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'payment_detail_id'
    },
    voucherId: {
        type: DataTypes.BIGINT,
        allowNull: false,
        field: 'voucher_id'
    },
    paymentMode: {
        type: DataTypes.STRING(20),
        validate: {
            isIn: [['Cash', 'Cheque', 'Bank Transfer', 'UPI', 'Card']]
        },
        field: 'payment_mode'
    },
    bankName: {
        type: DataTypes.STRING(100),
        field: 'bank_name'
    },
    instrumentNo: {
        type: DataTypes.STRING(50),
        field: 'instrument_no'
    },
    instrumentDate: {
        type: DataTypes.DATEONLY,
        field: 'instrument_date'
    }
}, {
    tableName: 'voucher_payment_details',
    timestamps: false
});

module.exports = VoucherPaymentDetail;
