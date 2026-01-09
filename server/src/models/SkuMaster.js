const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const SkuMaster = sequelize.define('SkuMaster', {
    skuId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'sku_id'
    },
    skuName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'sku_name'
    }
}, {
    tableName: 'sku_master',
    timestamps: false
});

module.exports = SkuMaster;
