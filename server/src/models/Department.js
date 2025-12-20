const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Department = sequelize.define('Department', {
    deptId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'dept_id'
    },
    deptName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'dept_name'
    },
    headEmployeeId: {
        type: DataTypes.INTEGER,
        field: 'head_employee_id'
    }
}, {
    tableName: 'departments',
    timestamps: false
});

module.exports = Department;
