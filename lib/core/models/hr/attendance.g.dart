// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Attendance _$AttendanceFromJson(Map<String, dynamic> json) => Attendance(
  attendanceId: (json['attendance_id'] as num?)?.toInt(),
  employeeId: (json['employee_id'] as num).toInt(),
  attendanceDate: DateTime.parse(json['attendance_date'] as String),
  checkInTime: json['check_in_time'] == null
      ? null
      : DateTime.parse(json['check_in_time'] as String),
  checkOutTime: json['check_out_time'] == null
      ? null
      : DateTime.parse(json['check_out_time'] as String),
  status:
      $enumDecodeNullable(_$AttendanceStatusEnumMap, json['status']) ??
      AttendanceStatus.present,
  isLateEntry: json['is_late_entry'] as bool? ?? false,
);

Map<String, dynamic> _$AttendanceToJson(Attendance instance) =>
    <String, dynamic>{
      'attendance_id': instance.attendanceId,
      'employee_id': instance.employeeId,
      'attendance_date': instance.attendanceDate.toIso8601String(),
      'check_in_time': instance.checkInTime?.toIso8601String(),
      'check_out_time': instance.checkOutTime?.toIso8601String(),
      'status': _$AttendanceStatusEnumMap[instance.status]!,
      'is_late_entry': instance.isLateEntry,
    };

const _$AttendanceStatusEnumMap = {
  AttendanceStatus.present: 'Present',
  AttendanceStatus.absent: 'Absent',
  AttendanceStatus.halfDay: 'HalfDay',
  AttendanceStatus.leave: 'Leave',
};
