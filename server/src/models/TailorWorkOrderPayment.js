const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const TailorWorkOrderPayment = sequelize.define('TailorWorkOrderPayment', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    orderId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'order_id'
    },
    paymentVoucherId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'payment_voucher_id'
    }
}, {
    tableName: 'tailor_work_order_payments',
    timestamps: false
});

module.exports = TailorWorkOrderPayment;
