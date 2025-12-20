const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const PriceList = sequelize.define('PriceList', {
    priceListId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'price_list_id'
    },
    priceListName: {
        type: DataTypes.STRING(100),
        field: 'price_list_name'
    },
    validFrom: {
        type: DataTypes.DATEONLY,
        field: 'valid_from'
    },
    validTo: {
        type: DataTypes.DATEONLY,
        field: 'valid_to'
    },
    currency: {
        type: DataTypes.STRING(10),
        defaultValue: 'INR'
    }
}, {
    tableName: 'price_lists',
    timestamps: false
});

module.exports = PriceList;
