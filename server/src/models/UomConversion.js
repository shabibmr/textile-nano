const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const UomConversion = sequelize.define('UomConversion', {
    uomConvId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'uom_conv_id'
    },
    baseUnit: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'base_unit'
    },
    toUnit: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'to_unit'
    },
    itemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'item_id'
    },
    conversionFactor: {
        type: DataTypes.DECIMAL(15, 6),
        allowNull: false,
        field: 'conversion_factor'
    },
    barcode: {
        type: DataTypes.STRING(100),
        allowNull: true
    }
}, {
    tableName: 'uom_conversions',
    timestamps: false
});

module.exports = UomConversion;
