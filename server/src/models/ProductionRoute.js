const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const ProductionRoute = sequelize.define('ProductionRoute', {
    prodRouteId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'prod_route_id'
    },
    prodRouteName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'prod_route_name'
    },
    prodUnit: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'prod_unit'
    }
}, {
    tableName: 'production_routes',
    timestamps: false
});

module.exports = ProductionRoute;
