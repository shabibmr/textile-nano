const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const PayrollTransaction = sequelize.define('PayrollTransaction', {
    payrollId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'payroll_id'
    },
    employeeId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'employee_id'
    },
    monthYear: {
        type: DataTypes.STRING(7),
        field: 'month_year'
    },
    generationDate: {
        type: DataTypes.DATEONLY,
        field: 'generation_date'
    },
    basicPay: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'basic_pay'
    },
    hra: {
        type: DataTypes.DECIMAL(15, 2)
    },
    allowances: {
        type: DataTypes.DECIMAL(15, 2)
    },
    overtimeAmount: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'overtime_amount'
    },
    pfDeduction: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'pf_deduction'
    },
    taxDeduction: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'tax_deduction'
    },
    loanDeduction: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'loan_deduction'
    },
    netPayable: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'net_payable'
    },
    paymentStatus: {
        type: DataTypes.STRING(20),
        defaultValue: 'Pending',
        validate: {
            isIn: [['Pending', 'Paid']]
        },
        field: 'payment_status'
    }
}, {
    tableName: 'payroll_transactions',
    timestamps: false
});

module.exports = PayrollTransaction;
