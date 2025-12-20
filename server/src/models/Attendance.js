const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Attendance = sequelize.define('Attendance', {
    attendanceId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'attendance_id'
    },
    employeeId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'employee_id'
    },
    attendanceDate: {
        type: DataTypes.DATEONLY,
        allowNull: false,
        field: 'attendance_date'
    },
    checkInTime: {
        type: DataTypes.DATE,
        field: 'check_in_time'
    },
    checkOutTime: {
        type: DataTypes.DATE,
        field: 'check_out_time'
    },
    status: {
        type: DataTypes.STRING(20),
        defaultValue: 'Present',
        validate: {
            isIn: [['Present', 'Absent', 'HalfDay', 'Leave']]
        }
    },
    isLateEntry: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_late_entry'
    }
}, {
    tableName: 'attendance',
    timestamps: false
});

module.exports = Attendance;
