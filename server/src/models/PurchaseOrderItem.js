const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const PurchaseOrderItem = sequelize.define('PurchaseOrderItem', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true
    },
    quantity: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false
    },
    unitCost: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false
    },
    taxAmount: {
        type: DataTypes.DECIMAL(15, 2),
        defaultValue: 0.0
    }
}, {
    timestamps: true
});

module.exports = PurchaseOrderItem;
