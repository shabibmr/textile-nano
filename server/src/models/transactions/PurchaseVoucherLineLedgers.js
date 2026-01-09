const { DataTypes } = require('sequelize');
const sequelize = require('../../config/database');

const PurchaseVoucherLineLedgers = sequelize.define('PurchaseVoucherLineLedgers', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    mainId: { type: DataTypes.INTEGER, allowNull: false, field: 'main_id' },
    ledgerId: { type: DataTypes.INTEGER, allowNull: false, field: 'ledger_id' },
    debitAmount: { type: DataTypes.DECIMAL(15, 2), defaultValue: 0, field: 'debit_amount' },
    creditAmount: { type: DataTypes.DECIMAL(15, 2), defaultValue: 0, field: 'credit_amount' },
    narration: { type: DataTypes.TEXT }
}, { tableName: 'PURCHASE_VOUCHER_Line_Ledgers', timestamps: false });

module.exports = PurchaseVoucherLineLedgers;
