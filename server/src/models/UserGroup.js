const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const UserGroup = sequelize.define('UserGroup', {
    groupId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'group_id'
    },
    groupName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'group_name'
    },
    description: {
        type: DataTypes.TEXT
    },
    createdBy: {
        type: DataTypes.INTEGER,
        field: 'created_by'
    },
    modifiedBy: {
        type: DataTypes.INTEGER,
        field: 'modified_by'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'user_groups',
    createdAt: 'created_at',
    updatedAt: 'modified_at'
});

module.exports = UserGroup;
