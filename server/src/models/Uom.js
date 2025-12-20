const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Uom = sequelize.define('Uom', {
    uomId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'uom_id'
    },
    uomName: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'uom_name'
    },
    uomSymbol: {
        type: DataTypes.STRING(20),
        field: 'uom_symbol'
    },
    decimalPoints: {
        type: DataTypes.INTEGER,
        defaultValue: 0,
        field: 'decimal_points'
    }
}, {
    tableName: 'uom',
    timestamps: false
});

module.exports = Uom;
