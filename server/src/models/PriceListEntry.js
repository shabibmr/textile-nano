const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const PriceListEntry = sequelize.define('PriceListEntry', {
    entryId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'entry_id'
    },
    priceListId: {
        type: DataTypes.INTEGER,
        field: 'price_list_id'
    },
    itemId: {
        type: DataTypes.INTEGER,
        field: 'item_id'
    },
    rate: {
        type: DataTypes.DECIMAL(15, 2)
    },
    minQuantity: {
        type: DataTypes.DECIMAL(15, 2),
        defaultValue: 1,
        field: 'min_quantity'
    }
}, {
    tableName: 'price_list_entries',
    timestamps: false
});

module.exports = PriceListEntry;
