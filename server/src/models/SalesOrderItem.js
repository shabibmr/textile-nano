const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const SalesOrderItem = sequelize.define('SalesOrderItem', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  quantity: {
    type: DataTypes.DECIMAL(15, 3),
    allowNull: false
  },
  unitPrice: {
    type: DataTypes.DECIMAL(15, 2),
    allowNull: false
  },
  taxAmount: {
    type: DataTypes.DECIMAL(15, 2),
    defaultValue: 0.0
  },
  discountAmount: {
    type: DataTypes.DECIMAL(15, 2),
    defaultValue: 0.0
  }
}, {
  timestamps: true
});

module.exports = SalesOrderItem;
