const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const PurchaseOrder = sequelize.define('PurchaseOrder', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true
    },
    poNumber: {
        type: DataTypes.STRING,
        allowNull: false,
        unique: true
    },
    orderDate: {
        type: DataTypes.DATE,
        defaultValue: DataTypes.NOW
    },
    status: {
        type: DataTypes.ENUM('draft', 'ordered', 'received', 'cancelled'),
        defaultValue: 'draft'
    },
    taxTotal: {
        type: DataTypes.DECIMAL(15, 2),
        defaultValue: 0.0
    },
    remarks: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    tenantId: {
        type: DataTypes.UUID,
        allowNull: false
    }
}, {
    timestamps: true
});

module.exports = PurchaseOrder;
