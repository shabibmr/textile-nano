import 'package:json_annotation/json_annotation.dart';

part 'attendance.g.dart';

enum AttendanceStatus {
  @JsonValue('Present')
  present,
  @JsonValue('Absent')
  absent,
  @JsonValue('HalfDay')
  halfDay,
  @JsonValue('Leave')
  leave,
}

@JsonSerializable()
class Attendance {
  @JsonKey(name: 'attendance_id')
  final int? attendanceId;

  @JsonKey(name: 'employee_id')
  final int employeeId;

  @JsonKey(name: 'attendance_date')
  final DateTime attendanceDate;

  @JsonKey(name: 'check_in_time')
  final DateTime? checkInTime;

  @JsonKey(name: 'check_out_time')
  final DateTime? checkOutTime;

  @JsonKey(name: 'status')
  final AttendanceStatus status;

  @JsonKey(name: 'is_late_entry')
  final bool isLateEntry;

  const Attendance({
    this.attendanceId,
    required this.employeeId,
    required this.attendanceDate,
    this.checkInTime,
    this.checkOutTime,
    this.status = AttendanceStatus.present,
    this.isLateEntry = false,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) =>
      _$AttendanceFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceToJson(this);

  Attendance copyWith({
    int? attendanceId,
    int? employeeId,
    DateTime? attendanceDate,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    AttendanceStatus? status,
    bool? isLateEntry,
  }) {
    return Attendance(
      attendanceId: attendanceId ?? this.attendanceId,
      employeeId: employeeId ?? this.employeeId,
      attendanceDate: attendanceDate ?? this.attendanceDate,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      status: status ?? this.status,
      isLateEntry: isLateEntry ?? this.isLateEntry,
    );
  }
}
