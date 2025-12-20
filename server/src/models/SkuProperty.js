const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const SkuProperty = sequelize.define('SkuProperty', {
    propId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'prop_id'
    },
    itemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'item_id'
    },
    propertyName: {
        type: DataTypes.STRING(50),
        field: 'property_name'
    },
    propertyValue: {
        type: DataTypes.STRING(50),
        field: 'property_value'
    }
}, {
    tableName: 'sku_properties',
    timestamps: false
});

module.exports = SkuProperty;
