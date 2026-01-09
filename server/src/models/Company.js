const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Company = sequelize.define('Company', {
    companyId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'company_id'
    },
    companyName: {
        type: DataTypes.STRING(150),
        allowNull: false,
        field: 'company_name'
    },
    legalName: {
        type: DataTypes.STRING(200),
        field: 'legal_name'
    },
    address: {
        type: DataTypes.TEXT,
        field: 'address'
    },
    gstin: {
        type: DataTypes.STRING(15),
        field: 'gstin'
    },
    pan: {
        type: DataTypes.STRING(10),
        field: 'pan'
    },
    logo: {
        type: DataTypes.STRING(255),
        field: 'logo'
    },
    fiscalYearStart: {
        type: DataTypes.DATEONLY,
        field: 'fiscal_year_start'
    },
    baseCurrency: {
        type: DataTypes.STRING(3),
        defaultValue: 'INR',
        field: 'base_currency'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'companies',
    createdAt: 'created_at',
    updatedAt: false
});

module.exports = Company;
