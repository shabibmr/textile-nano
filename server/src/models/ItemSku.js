const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const ItemSku = sequelize.define('ItemSku', {
    itemSkuId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'item_sku_id'
    },
    itemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'item_id'
    },
    skuId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'sku_id'
    },
    skuCode: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'sku_code'
    },
    skuBarcode: {
        type: DataTypes.STRING(100),
        field: 'sku_barcode'
    }
}, {
    tableName: 'item_sku',
    timestamps: false
});

module.exports = ItemSku;
