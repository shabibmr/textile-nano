const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const StockLedger = sequelize.define('StockLedger', {
    entryId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'entry_id'
    },
    transactionDate: {
        type: DataTypes.DATEONLY,
        field: 'transaction_date'
    },
    voucherId: {
        type: DataTypes.BIGINT,
        field: 'voucher_id'
    },
    voucherDetailId: {
        type: DataTypes.BIGINT,
        field: 'voucher_detail_id'
    },
    itemId: {
        type: DataTypes.INTEGER,
        field: 'item_id'
    },
    godownId: {
        type: DataTypes.INTEGER,
        field: 'godown_id'
    },
    batchId: {
        type: DataTypes.BIGINT,
        field: 'batch_id'
    },
    qtyIn: {
        type: DataTypes.DECIMAL(15, 4),
        defaultValue: 0,
        field: 'qty_in'
    },
    qtyOut: {
        type: DataTypes.DECIMAL(15, 4),
        defaultValue: 0,
        field: 'qty_out'
    },
    rate: {
        type: DataTypes.DECIMAL(15, 2)
    }
}, {
    tableName: 'stock_ledger',
    timestamps: false
});

module.exports = StockLedger;
