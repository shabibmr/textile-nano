const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const TailorWorkOrderMaterial = sequelize.define('TailorWorkOrderMaterial', {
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
    itemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'item_id'
    },
    uomId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'uom_id'
    },
    quantity: {
        type: DataTypes.DECIMAL(15, 4),
        allowNull: false
    }
}, {
    tableName: 'tailor_work_order_materials',
    timestamps: false
});

module.exports = TailorWorkOrderMaterial;
