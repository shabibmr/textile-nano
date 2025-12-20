const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const ItemCategory = sequelize.define('ItemCategory', {
    categoryId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'category_id'
    },
    categoryName: {
        type: DataTypes.STRING(100),
        field: 'category_name'
    },
    parentCategoryId: {
        type: DataTypes.INTEGER,
        field: 'parent_category_id'
    }
}, {
    tableName: 'item_categories',
    timestamps: false
});

module.exports = ItemCategory;
