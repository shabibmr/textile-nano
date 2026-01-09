const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const AccountGroup = sequelize.define('AccountGroup', {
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
    },
    nature: {
        type: DataTypes.STRING(20),
        validate: {
            isIn: [['Assets', 'Liabilities', 'Equities', 'Income', 'Expense']]
        }
    }
}, {
    tableName: 'account_groups',
    timestamps: false
});

module.exports = AccountGroup;
