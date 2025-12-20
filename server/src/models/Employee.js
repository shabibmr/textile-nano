const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Employee = sequelize.define('Employee', {
    employeeId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'employee_id'
    },
    userId: {
        type: DataTypes.INTEGER,
        field: 'user_id'
    },
    designationId: {
        type: DataTypes.INTEGER,
        field: 'designation_id'
    },
    departmentId: {
        type: DataTypes.INTEGER,
        field: 'department_id'
    },
    firstName: {
        type: DataTypes.STRING(100),
        field: 'first_name'
    },
    lastName: {
        type: DataTypes.STRING(100),
        field: 'last_name'
    },
    employeeCode: {
        type: DataTypes.STRING(50),
        unique: true,
        field: 'employee_code'
    },
    dateOfJoining: {
        type: DataTypes.DATEONLY,
        field: 'date_of_joining'
    },
    contactDetails: {
        type: DataTypes.STRING(255),
        field: 'contact_details'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'employees',
    createdAt: 'created_at',
    updatedAt: false
});

module.exports = Employee;
