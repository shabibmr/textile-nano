const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const VoucherShippingDetail = sequelize.define('VoucherShippingDetail', {
    shippingId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'shipping_id'
    },
    voucherId: {
        type: DataTypes.BIGINT,
        allowNull: false,
        field: 'voucher_id'
    },
    transporterName: {
        type: DataTypes.STRING(100),
        field: 'transporter_name'
    },
    vehicleNo: {
        type: DataTypes.STRING(20),
        field: 'vehicle_no'
    },
    lrNo: {
        type: DataTypes.STRING(50),
        field: 'lr_no'
    },
    lrDate: {
        type: DataTypes.DATEONLY,
        field: 'lr_date'
    },
    destinationDistance: {
        type: DataTypes.DECIMAL(10, 2),
        field: 'destination_distance'
    },
    packedBy: {
        type: DataTypes.INTEGER,
        field: 'packed_by'
    },
    checkedBy: {
        type: DataTypes.INTEGER,
        field: 'checked_by'
    }
}, {
    tableName: 'voucher_shipping_details',
    timestamps: false
});

module.exports = VoucherShippingDetail;
