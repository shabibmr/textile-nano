const { DataTypes } = require('sequelize');
const sequelize = require('../../config/database');

const DeliveryNoteLineLedgers = sequelize.define('DeliveryNoteLineLedgers', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    mainId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'main_id'
    },
    ledgerId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'ledger_id'
    },
    debitAmount: {
        type: DataTypes.DECIMAL(15, 2),
        defaultValue: 0,
        field: 'debit_amount'
    },
    creditAmount: {
        type: DataTypes.DECIMAL(15, 2),
        defaultValue: 0,
        field: 'credit_amount'
    },
    narration: {
        type: DataTypes.TEXT
    }
}, {
    tableName: 'DELIVERY_NOTE_Line_Ledgers',
    timestamps: false
});

module.exports = DeliveryNoteLineLedgers;
