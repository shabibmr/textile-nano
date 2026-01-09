const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Godown = sequelize.define('Godown', {
    godownId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'godown_id'
    },
    godownName: {
        type: DataTypes.STRING(100),
        field: 'godown_name'
    },
    locationName: {
        type: DataTypes.STRING(100),
        field: 'location_name'
    },
    isProductionUnit: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_production_unit'
    },
    isProfitCentre: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_profit_centre'
    },
    default: {
        type: DataTypes.BOOLEAN,
        defaultValue: false
    }
}, {
    tableName: 'godowns',
    timestamps: false
});

module.exports = Godown;
