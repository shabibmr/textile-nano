const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Designation = sequelize.define('Designation', {
    designationId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'designation_id'
    },
    designationName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'designation_name'
    },
    parentDesignationId: {
        type: DataTypes.INTEGER,
        field: 'parent_designation_id'
    },
    description: {
        type: DataTypes.TEXT
    }
}, {
    tableName: 'designations',
    createdAt: 'created_at',
    updatedAt: false
});

module.exports = Designation;
