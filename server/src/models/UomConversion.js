const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const UomConversion = sequelize.define('UomConversion', {
    conversionId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'conversion_id'
    },
    fromUomId: {
        type: DataTypes.INTEGER,
        field: 'from_uom_id'
    },
    toUomId: {
        type: DataTypes.INTEGER,
        field: 'to_uom_id'
    },
    conversionFactor: {
        type: DataTypes.DECIMAL(15, 6),
        field: 'conversion_factor'
    }
}, {
    tableName: 'uom_conversions',
    timestamps: false
});

module.exports = UomConversion;
