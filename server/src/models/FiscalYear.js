const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const FiscalYear = sequelize.define('FiscalYear', {
    fiscalYearId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'fiscal_year_id'
    },
    yearName: {
        type: DataTypes.STRING(20),
        allowNull: false,
        field: 'year_name'
    },
    startDate: {
        type: DataTypes.DATEONLY,
        allowNull: false,
        field: 'start_date'
    },
    endDate: {
        type: DataTypes.DATEONLY,
        allowNull: false,
        field: 'end_date'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'fiscal_years',
    timestamps: false
});

module.exports = FiscalYear;
