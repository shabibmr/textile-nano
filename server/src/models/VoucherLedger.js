const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const VoucherLedger = sequelize.define('VoucherLedger', {
    detailId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'detail_id'
    },
    voucherId: {
        type: DataTypes.BIGINT,
        field: 'voucher_id'
    },
    ledgerId: {
        type: DataTypes.INTEGER,
        field: 'ledger_id'
    },
    amount: {
        type: DataTypes.DECIMAL(15, 2)
    },
    type: {
        type: DataTypes.STRING(2),
        allowNull: false,
        validate: {
            isIn: [['Dr', 'Cr']]
        }
    },
    narration: {
        type: DataTypes.STRING(255)
    }
}, {
    tableName: 'voucher_ledgers',
    timestamps: false
});

module.exports = VoucherLedger;
