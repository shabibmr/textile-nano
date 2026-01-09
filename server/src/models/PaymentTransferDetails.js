const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const PaymentTransferDetails = sequelize.define('PaymentTransferDetails', {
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
        comment: 'PAYMENT_VOUCHER or RECEIPT_VOUCHER'
    },
    paymentMode: {
        type: DataTypes.STRING(20),
        allowNull: false,
        field: 'payment_mode',
        validate: {
            isIn: [['Cash', 'Cheque', 'Bank Transfer', 'NEFT', 'RTGS', 'IMPS', 'UPI', 'Card', 'Others']]
        }
    },
    instrumentNo: {
        type: DataTypes.STRING(50),
        field: 'instrument_no',
        comment: 'Cheque number, transaction ID, etc.'
    },
    instrumentDate: {
        type: DataTypes.DATEONLY,
        field: 'instrument_date'
    },
    bankName: {
        type: DataTypes.STRING(100),
        field: 'bank_name'
    },
    branchName: {
        type: DataTypes.STRING(100),
        field: 'branch_name'
    },
    ifscCode: {
        type: DataTypes.STRING(20),
        field: 'ifsc_code'
    },
    accountNo: {
        type: DataTypes.STRING(50),
        field: 'account_no'
    },
    amount: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false
    },
    narration: {
        type: DataTypes.TEXT
    },
    clearanceDate: {
        type: DataTypes.DATEONLY,
        field: 'clearance_date',
        comment: 'Date when payment was cleared (for cheques)'
    },
    status: {
        type: DataTypes.STRING(20),
        defaultValue: 'Pending',
        validate: {
            isIn: [['Pending', 'Cleared', 'Bounced', 'Cancelled']]
        }
    }
}, {
    tableName: 'payment_transfer_details',
    timestamps: false,
    indexes: [
        {
            fields: ['voucher_id', 'voucher_type']
        },
        {
            fields: ['instrument_no']
        }
    ]
});

module.exports = PaymentTransferDetails;
