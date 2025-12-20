const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Brand = sequelize.define('Brand', {
    brandId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'brand_id'
    },
    brandName: {
        type: DataTypes.STRING(100),
        field: 'brand_name'
    },
    manufacturer: {
        type: DataTypes.STRING(100)
    }
}, {
    tableName: 'brands',
    timestamps: false
});

module.exports = Brand;
