const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const SalesOrder = sequelize.define('SalesOrder', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true
    },
    orderNumber: {
        type: DataTypes.STRING,
        allowNull: false,
        unique: true
    },
    orderDate: {
        type: DataTypes.DATE,
        defaultValue: DataTypes.NOW
    },
    status: {
        type: DataTypes.ENUM('draft', 'confirmed', 'shipped', 'delivered', 'cancelled'),
        defaultValue: 'draft'
    },
    taxTotal: {
        type: DataTypes.DECIMAL(15, 2),
        defaultValue: 0.0
    },
    discountTotal: {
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

module.exports = SalesOrder;
