const { DataTypes } = require('sequelize');
const sequelize = require('../../config/database');

const SalesVoucherMain = sequelize.define('SalesVoucherMain', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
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
    referenceNo: {
        type: DataTypes.STRING(50),
        field: 'reference_no'
    },
    narration: {
        type: DataTypes.TEXT
    },
    createdBy: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'created_by'
    },
    createdOn: {
        type: DataTypes.DATE,
        allowNull: false,
        defaultValue: DataTypes.NOW,
        field: 'created_on'
    },
    modifiedBy: {
        type: DataTypes.INTEGER,
        field: 'modified_by'
    },
    modifiedOn: {
        type: DataTypes.DATE,
        field: 'modified_on'
    },
    branchId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'branch_id'
    },
    fiscalYear: {
        type: DataTypes.STRING(20),
        allowNull: false,
        field: 'fiscal_year'
    },
    status: {
        type: DataTypes.STRING(20),
        allowNull: false,
        defaultValue: 'Draft'
    },
    isCancelled: {
        type: DataTypes.BOOLEAN,
        allowNull: false,
        defaultValue: false,
        field: 'is_cancelled'
    },
    ledgerId: {
        type: DataTypes.INTEGER,
        field: 'ledger_id'
    },
    contactId: {
        type: DataTypes.INTEGER,
        field: 'contact_id'
    },
    currencyId: {
        type: DataTypes.INTEGER,
        field: 'currency_id'
    },
    exchangeRate: {
        type: DataTypes.DECIMAL(10, 4),
        defaultValue: 1.0000,
        field: 'exchange_rate'
    },
    totalAmount: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false,
        field: 'total_amount'
    },
    subTotal: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'sub_total'
    },
    taxTotal: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'tax_total'
    },
    discountTotal: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'discount_total'
    },
    roundOff: {
        type: DataTypes.DECIMAL(10, 2),
        field: 'round_off'
    },
    godownId: {
        type: DataTypes.INTEGER,
        field: 'godown_id'
    }
}, {
    tableName: 'SALES_VOUCHER_Main',
    timestamps: false
});

module.exports = SalesVoucherMain;
