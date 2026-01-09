const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Branch = sequelize.define('Branch', {
    branchId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'branch_id'
    },
    companyId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'company_id'
    },
    branchName: {
        type: DataTypes.STRING(150),
        allowNull: false,
        field: 'branch_name'
    },
    branchCode: {
        type: DataTypes.STRING(50),
        unique: true,
        field: 'branch_code'
    },
    address: {
        type: DataTypes.TEXT,
        field: 'address'
    },
    gstin: {
        type: DataTypes.STRING(15),
        field: 'gstin'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'branches',
    createdAt: 'created_at',
    updatedAt: false
});

module.exports = Branch;
