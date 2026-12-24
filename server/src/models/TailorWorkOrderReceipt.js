const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const TailorWorkOrderReceipt = sequelize.define('TailorWorkOrderReceipt', {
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
    receiptVoucherId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'receipt_voucher_id'
    }
}, {
    tableName: 'tailor_work_order_receipts',
    timestamps: false
});

module.exports = TailorWorkOrderReceipt;
