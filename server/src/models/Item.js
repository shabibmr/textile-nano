const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Item = sequelize.define('Item', {
    itemId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'item_id'
    },
    itemName: {
        type: DataTypes.STRING(200),
        allowNull: false,
        field: 'item_name'
    },
    itemNameLocal: {
        type: DataTypes.STRING(200),
        field: 'item_name_local'
    },
    itemCode: {
        type: DataTypes.STRING(50),
        unique: true,
        field: 'item_code'
    },
    skuCode: {
        type: DataTypes.STRING(50),
        field: 'sku_code'
    },
    barcode: {
        type: DataTypes.STRING(100)
    },
    groupId: {
        type: DataTypes.INTEGER,
        field: 'group_id'
    },
    categoryId: {
        type: DataTypes.INTEGER,
        field: 'category_id'
    },
    brandId: {
        type: DataTypes.INTEGER,
        field: 'brand_id'
    },
    defaultUomId: {
        type: DataTypes.INTEGER,
        field: 'default_uom_id'
    },
    taxId: {
        type: DataTypes.INTEGER,
        field: 'tax_id'
    },
    description: {
        type: DataTypes.TEXT
    },
    hsnCode: {
        type: DataTypes.STRING(20),
        field: 'hsn_code'
    },
    stdCost: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'std_cost'
    },
    defaultPrice: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'default_price'
    },
    reorderLevel: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'reorder_level'
    },
    shelfLifeDays: {
        type: DataTypes.INTEGER,
        field: 'shelf_life_days'
    },
    warrantyDays: {
        type: DataTypes.INTEGER,
        field: 'warranty_days'
    },
    weight: {
        type: DataTypes.DECIMAL(10, 4)
    },
    isSalesItem: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_sales_item'
    },
    isPurchaseItem: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_purchase_item'
    },
    isStockMonitored: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_stock_monitored'
    },
    isBatchProcessed: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_batch_processed'
    },
    isSerialNumbered: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_serial_numbered'
    },
    displayImageUrl: {
        type: DataTypes.STRING(255),
        field: 'display_image_url'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'items',
    timestamps: false
});

module.exports = Item;
