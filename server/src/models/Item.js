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
    isProduced: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_produced'
    },
    isSemiFinished: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_semi_finished'
    },
    isPerishable: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_perishable'
    },
    isRawMaterial: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_raw_material'
    },
    isCustomItem: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_custom_item'
    },
    isWeighed: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_weighed'
    },
    isFavourite: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_favourite'
    },
    taxRate: {
        type: DataTypes.DECIMAL(5, 2),
        defaultValue: 0,
        field: 'tax_rate'
    },
    storageLocation: {
        type: DataTypes.STRING(100),
        field: 'storage_location'
    },
    uomConversions: {
        type: DataTypes.TEXT,
        field: 'uom_conversions'
    },
    taxClass: {
        type: DataTypes.STRING(50),
        field: 'tax_class'
    },
    defaultVendor: {
        type: DataTypes.INTEGER,
        field: 'default_vendor'
    },
    defaultSection: {
        type: DataTypes.STRING(100),
        field: 'default_section'
    },
    itemAliases: {
        type: DataTypes.TEXT,
        field: 'item_aliases'
    },
    itemPlu: {
        type: DataTypes.STRING(50),
        field: 'item_plu'
    },
    maxDiscountAllowed: {
        type: DataTypes.DECIMAL(5, 2),
        field: 'max_discount_allowed'
    },
    openingBalanceDate: {
        type: DataTypes.DATE,
        field: 'opening_balance_date'
    },
    openingBalanceQuantity: {
        type: DataTypes.DECIMAL(15, 4),
        field: 'opening_balance_quantity'
    },
    openingBalanceValue: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'opening_balance_value'
    },
    godownWiseBatchwiseEntries: {
        type: DataTypes.TEXT,
        field: 'godown_wise_batchwise_entries'
    },
    kotPrinters: {
        type: DataTypes.TEXT,
        field: 'kot_printers'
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
