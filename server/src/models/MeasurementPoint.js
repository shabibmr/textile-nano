const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const MeasurementPoint = sequelize.define('MeasurementPoint', {
    pointId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'point_id'
    },
    itemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'item_id'
    },
    pointName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'point_name'
    }
}, {
    tableName: 'measurement_points',
    timestamps: false
});

module.exports = MeasurementPoint;
