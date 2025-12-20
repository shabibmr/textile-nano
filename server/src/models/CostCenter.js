const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const CostCenter = sequelize.define('CostCenter', {
    costCenterId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'cost_center_id'
    },
    centerName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'center_name'
    },
    code: {
        type: DataTypes.STRING(20)
    },
    parentCenterId: {
        type: DataTypes.INTEGER,
        field: 'parent_center_id'
    }
}, {
    tableName: 'cost_centers',
    timestamps: false
});

module.exports = CostCenter;
