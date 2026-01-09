const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const VoucherExportMapping = sequelize.define('VoucherExportMapping', {
    mappingId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'mapping_id'
    },
    voucherId: {
        type: DataTypes.BIGINT,
        allowNull: false,
        field: 'voucher_id'
    },
    voucherType: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'voucher_type'
    },
    exportInvoiceNo: {
        type: DataTypes.STRING(50),
        field: 'export_invoice_no'
    },
    exportDate: {
        type: DataTypes.DATEONLY,
        field: 'export_date'
    },
    portCode: {
        type: DataTypes.STRING(20),
        field: 'port_code'
    },
    shippingBillNo: {
        type: DataTypes.STRING(50),
        field: 'shipping_bill_no'
    },
    shippingBillDate: {
        type: DataTypes.DATEONLY,
        field: 'shipping_bill_date'
    },
    countryOfDestination: {
        type: DataTypes.STRING(100),
        field: 'country_of_destination'
    },
    exportCurrency: {
        type: DataTypes.STRING(10),
        field: 'export_currency'
    },
    exportValue: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'export_value'
    },
    freightCharges: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'freight_charges'
    },
    insuranceCharges: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'insurance_charges'
    },
    exporterGstin: {
        type: DataTypes.STRING(20),
        field: 'exporter_gstin'
    }
}, {
    tableName: 'voucher_export_mapping',
    timestamps: false,
    indexes: [
        {
            fields: ['voucher_id', 'voucher_type']
        },
        {
            fields: ['export_invoice_no']
        }
    ]
});

module.exports = VoucherExportMapping;
