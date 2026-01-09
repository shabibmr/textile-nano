const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const BillToBillMapping = sequelize.define('BillToBillMapping', {
    mappingId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'mapping_id'
    },
    parentVoucherId: {
        type: DataTypes.BIGINT,
        allowNull: false,
        field: 'parent_voucher_id',
        comment: 'Reference to the original invoice/bill'
    },
    parentVoucherType: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'parent_voucher_type'
    },
    childVoucherId: {
        type: DataTypes.BIGINT,
        allowNull: false,
        field: 'child_voucher_id',
        comment: 'Reference to the payment/receipt voucher'
    },
    childVoucherType: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'child_voucher_type'
    },
    amount: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false,
        comment: 'Amount settled/allocated'
    },
    settlementDate: {
        type: DataTypes.DATEONLY,
        field: 'settlement_date'
    },
    ledgerId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'ledger_id',
        comment: 'Customer/Vendor ledger'
    },
    narration: {
        type: DataTypes.TEXT
    },
    createdOn: {
        type: DataTypes.DATE,
        defaultValue: DataTypes.NOW,
        field: 'created_on'
    }
}, {
    tableName: 'bill_to_bill_mapping',
    timestamps: false,
    indexes: [
        {
            fields: ['parent_voucher_id', 'parent_voucher_type']
        },
        {
            fields: ['child_voucher_id', 'child_voucher_type']
        },
        {
            fields: ['ledger_id']
        }
    ]
});

module.exports = BillToBillMapping;
