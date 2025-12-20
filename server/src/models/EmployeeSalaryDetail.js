const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const EmployeeSalaryDetail = sequelize.define('EmployeeSalaryDetail', {
    salaryId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'salary_id'
    },
    employeeId: {
        type: DataTypes.INTEGER,
        field: 'employee_id'
    },
    basicPay: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'basic_pay'
    },
    allowanceDa: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'allowance_da'
    },
    allowanceTa: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'allowance_ta'
    },
    effectiveDate: {
        type: DataTypes.DATEONLY,
        field: 'effective_date'
    }
}, {
    tableName: 'employee_salary_details',
    timestamps: false
});

module.exports = EmployeeSalaryDetail;
