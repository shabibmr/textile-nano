const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const SkuMapping = sequelize.define('SkuMapping', {
    skuId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        field: 'sku_id'
    },
    propId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        field: 'prop_id'
    }
}, {
    tableName: 'sku_mapping',
    timestamps: false
});

module.exports = SkuMapping;
