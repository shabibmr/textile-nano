const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const BillOfMaterials = sequelize.define('BillOfMaterials', {
    prodItem: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        allowNull: false,
        field: 'prod_item'
    },
    rawItem: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        allowNull: false,
        field: 'raw_item'
    },
    quantity: {
        type: DataTypes.DECIMAL(15, 4),
        allowNull: false
    }
}, {
    tableName: 'bom',
    timestamps: false
});

module.exports = BillOfMaterials;
