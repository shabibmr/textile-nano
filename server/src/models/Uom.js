const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Uom = sequelize.define('Uom', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true
    },
    name: {
        type: DataTypes.STRING,
        allowNull: false
    },
    symbol: {
        type: DataTypes.STRING,
        allowNull: false
    },
    precision: {
        type: DataTypes.INTEGER,
        defaultValue: 2
    },
    tenantId: {
        type: DataTypes.UUID,
        allowNull: false
    }
}, {
    timestamps: true
});

module.exports = Uom;
