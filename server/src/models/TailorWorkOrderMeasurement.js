const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const TailorWorkOrderMeasurement = sequelize.define('TailorWorkOrderMeasurement', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    orderId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'order_id'
    },
    pointId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'point_id'
    },
    measuredLength: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false,
        field: 'measured_length'
    }
}, {
    tableName: 'tailor_work_order_measurements',
    timestamps: false
});

module.exports = TailorWorkOrderMeasurement;
