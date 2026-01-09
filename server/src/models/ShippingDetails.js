const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const ShippingDetails = sequelize.define('ShippingDetails', {
    detailId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'detail_id'
    },
    voucherId: {
        type: DataTypes.BIGINT,
        allowNull: false,
        field: 'voucher_id'
    },
    voucherType: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'voucher_type',
        comment: 'DELIVERY_NOTE, SALES_INVOICE, etc.'
    },
    consigneeName: {
        type: DataTypes.STRING(200),
        field: 'consignee_name'
    },
    shippingAddress: {
        type: DataTypes.TEXT,
        field: 'shipping_address'
    },
    city: {
        type: DataTypes.STRING(100)
    },
    state: {
        type: DataTypes.STRING(100)
    },
    pincode: {
        type: DataTypes.STRING(10)
    },
    country: {
        type: DataTypes.STRING(100)
    },
    contactPerson: {
        type: DataTypes.STRING(100),
        field: 'contact_person'
    },
    contactPhone: {
        type: DataTypes.STRING(20),
        field: 'contact_phone'
    },
    trackingNo: {
        type: DataTypes.STRING(100),
        field: 'tracking_no'
    },
    carrier: {
        type: DataTypes.STRING(100),
        comment: 'Shipping carrier/courier name'
    },
    shippingDate: {
        type: DataTypes.DATEONLY,
        field: 'shipping_date'
    },
    expectedDeliveryDate: {
        type: DataTypes.DATEONLY,
        field: 'expected_delivery_date'
    },
    actualDeliveryDate: {
        type: DataTypes.DATEONLY,
        field: 'actual_delivery_date'
    },
    shippingCharges: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'shipping_charges'
    },
    packagingCharges: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'packaging_charges'
    },
    numberOfPackages: {
        type: DataTypes.INTEGER,
        field: 'number_of_packages'
    },
    totalWeight: {
        type: DataTypes.DECIMAL(10, 3),
        field: 'total_weight',
        comment: 'Weight in kg'
    },
    deliveryStatus: {
        type: DataTypes.STRING(20),
        field: 'delivery_status',
        defaultValue: 'Pending',
        validate: {
            isIn: [['Pending', 'Shipped', 'In Transit', 'Delivered', 'Cancelled', 'Returned']]
        }
    },
    notes: {
        type: DataTypes.TEXT
    }
}, {
    tableName: 'shipping_details',
    timestamps: false,
    indexes: [
        {
            fields: ['voucher_id', 'voucher_type']
        },
        {
            fields: ['tracking_no']
        }
    ]
});

module.exports = ShippingDetails;
