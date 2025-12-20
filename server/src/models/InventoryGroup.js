const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const InventoryGroup = sequelize.define('InventoryGroup', {
    groupId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'group_id'
    },
    groupName: {
        type: DataTypes.STRING(100),
        field: 'group_name'
    },
    parentGroupId: {
        type: DataTypes.INTEGER,
        field: 'parent_group_id'
    }
}, {
    tableName: 'inventory_groups',
    timestamps: false
});

module.exports = InventoryGroup;
