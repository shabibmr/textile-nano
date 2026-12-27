const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const TailorWorkOrder = sequelize.define('TailorWorkOrder', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    voucherNo: {
        type: DataTypes.STRING(50),
        allowNull: false,
        unique: true,
        field: 'voucher_no'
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
    customerContactId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'customer_contact_id'
    },
    customerLedgerId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'customer_ledger_id'
    },
    tailorContactId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'tailor_contact_id'
    },
    tailorLedgerId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'tailor_ledger_id'
    },
    customerPrice: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false,
        field: 'customer_price'
    },
    stitchingRate: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false,
        field: 'stitching_rate'
    },
    expectedDelivery: {
        type: DataTypes.DATEONLY,
        allowNull: false,
        field: 'expected_delivery'
    },
    finishedItemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'finished_item_id'
    },
    // Set when the measurements were copied from a saved customer record.
    customerMeasurementId: {
        type: DataTypes.INTEGER,
        field: 'customer_measurement_id'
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
    salesVoucherId: {
        type: DataTypes.INTEGER,
        field: 'sales_voucher_id'
    },
    purchaseVoucherId: {
        type: DataTypes.INTEGER,
        field: 'purchase_voucher_id'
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
    }
}, {
    tableName: 'tailor_work_orders',
    timestamps: false
});

module.exports = TailorWorkOrder;
