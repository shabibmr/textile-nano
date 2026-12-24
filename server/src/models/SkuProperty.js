const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const SkuProperty = sequelize.define('SkuProperty', {
    propId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'prop_id'
    },
    propName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        unique: true,
        field: 'prop_name'
    }
}, {
    tableName: 'sku_properties',
    timestamps: false
});

module.exports = SkuProperty;
