const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Leave = sequelize.define('Leave', {
    leaveId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'leave_id'
    },
    employeeId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'employee_id'
    },
    leaveType: {
        type: DataTypes.STRING(20),
        validate: {
            isIn: [['Sick', 'Casual', 'Earned', 'Unpaid']]
        },
        field: 'leave_type'
    },
    startDate: {
        type: DataTypes.DATEONLY,
        field: 'start_date'
    },
    endDate: {
        type: DataTypes.DATEONLY,
        field: 'end_date'
    },
    reason: {
        type: DataTypes.TEXT
    },
    status: {
        type: DataTypes.STRING(20),
        defaultValue: 'Pending',
        validate: {
            isIn: [['Pending', 'Approved', 'Rejected']]
        }
    },
    approvedBy: {
        type: DataTypes.INTEGER,
        field: 'approved_by'
    }
}, {
    tableName: 'leaves',
    timestamps: false
});

module.exports = Leave;
