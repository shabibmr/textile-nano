import 'package:json_annotation/json_annotation.dart';

part 'leave.g.dart';

enum LeaveType {
  @JsonValue('Sick')
  sick,
  @JsonValue('Casual')
  casual,
  @JsonValue('Earned')
  earned,
  @JsonValue('Unpaid')
  unpaid,
}

enum LeaveStatus {
  @JsonValue('Pending')
  pending,
  @JsonValue('Approved')
  approved,
  @JsonValue('Rejected')
  rejected,
}

@JsonSerializable()
class Leave {
  @JsonKey(name: 'leave_id')
  final int? leaveId;

  @JsonKey(name: 'employee_id')
  final int employeeId;

  @JsonKey(name: 'leave_type')
  final LeaveType leaveType;

  @JsonKey(name: 'start_date')
  final DateTime? startDate;

  @JsonKey(name: 'end_date')
  final DateTime? endDate;

  @JsonKey(name: 'reason')
  final String? reason;

  @JsonKey(name: 'status')
  final LeaveStatus status;

  @JsonKey(name: 'approved_by')
  final int? approvedBy;

  const Leave({
    this.leaveId,
    required this.employeeId,
    required this.leaveType,
    this.startDate,
    this.endDate,
    this.reason,
    this.status = LeaveStatus.pending,
    this.approvedBy,
  });

  factory Leave.fromJson(Map<String, dynamic> json) => _$LeaveFromJson(json);

  Map<String, dynamic> toJson() => _$LeaveToJson(this);

  Leave copyWith({
    int? leaveId,
    int? employeeId,
    LeaveType? leaveType,
    DateTime? startDate,
    DateTime? endDate,
    String? reason,
    LeaveStatus? status,
    int? approvedBy,
  }) {
    return Leave(
      leaveId: leaveId ?? this.leaveId,
      employeeId: employeeId ?? this.employeeId,
      leaveType: leaveType ?? this.leaveType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
    );
  }
}
