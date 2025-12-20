const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const SalesRoute = sequelize.define('SalesRoute', {
    routeId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'route_id'
    },
    routeName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'route_name'
    },
    salesmanId: {
        type: DataTypes.INTEGER,
        field: 'salesman_id'
    },
    description: {
        type: DataTypes.TEXT
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'sales_routes',
    timestamps: false
});

module.exports = SalesRoute;
