const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Voucher = sequelize.define('Voucher', {
    voucherId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'voucher_id'
    },
    voucherTypeId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'voucher_type_id'
    },
    fiscalYearId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'fiscal_year_id'
    },
    voucherNo: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'voucher_no'
    },
    voucherDate: {
        type: DataTypes.DATEONLY,
        allowNull: false,
        field: 'voucher_date'
    },
    ledgerId: {
        type: DataTypes.INTEGER,
        field: 'ledger_id'
    },
    contactId: {
        type: DataTypes.INTEGER,
        field: 'contact_id'
    },
    godownId: {
        type: DataTypes.INTEGER,
        field: 'godown_id'
    },
    projectId: {
        type: DataTypes.INTEGER,
        field: 'project_id'
    },
    costCenterId: {
        type: DataTypes.INTEGER,
        field: 'cost_center_id'
    },
    currency: {
        type: DataTypes.STRING(10),
        defaultValue: 'INR'
    },
    currencyConvRate: {
        type: DataTypes.DECIMAL(10, 4),
        defaultValue: 1.0000,
        field: 'currency_conv_rate'
    },
    subtotal: {
        type: DataTypes.DECIMAL(15, 2)
    },
    discountAmount: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'discount_amount'
    },
    taxAmount: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'tax_amount'
    },
    roundOff: {
        type: DataTypes.DECIMAL(10, 2),
        field: 'round_off'
    },
    grandTotal: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'grand_total'
    },
    status: {
        type: DataTypes.STRING(20),
        defaultValue: 'Draft',
        validate: {
            isIn: [['Draft', 'Approved', 'Cancelled']]
        }
    },
    narration: {
        type: DataTypes.TEXT
    },
    createdBy: {
        type: DataTypes.INTEGER,
        field: 'created_by'
    },
    modifiedBy: {
        type: DataTypes.INTEGER,
        field: 'modified_by'
    }
}, {
    tableName: 'vouchers',
    createdAt: 'created_at',
    updatedAt: 'modified_at'
});

module.exports = Voucher;
