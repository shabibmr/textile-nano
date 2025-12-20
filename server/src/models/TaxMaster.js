const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const TaxMaster = sequelize.define('TaxMaster', {
    taxId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'tax_id'
    },
    taxName: {
        type: DataTypes.STRING(50),
        field: 'tax_name'
    },
    totalRate: {
        type: DataTypes.DECIMAL(5, 2),
        field: 'total_rate'
    },
    cgstRate: {
        type: DataTypes.DECIMAL(5, 2),
        field: 'cgst_rate'
    },
    sgstRate: {
        type: DataTypes.DECIMAL(5, 2),
        field: 'sgst_rate'
    },
    igstRate: {
        type: DataTypes.DECIMAL(5, 2),
        field: 'igst_rate'
    },
    effectiveFrom: {
        type: DataTypes.DATEONLY,
        field: 'effective_from'
    }
}, {
    tableName: 'tax_masters',
    timestamps: false
});

module.exports = TaxMaster;
