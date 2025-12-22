// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leave.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Leave _$LeaveFromJson(Map<String, dynamic> json) => Leave(
  leaveId: (json['leave_id'] as num?)?.toInt(),
  employeeId: (json['employee_id'] as num).toInt(),
  leaveType: $enumDecode(_$LeaveTypeEnumMap, json['leave_type']),
  startDate: json['start_date'] == null
      ? null
      : DateTime.parse(json['start_date'] as String),
  endDate: json['end_date'] == null
      ? null
      : DateTime.parse(json['end_date'] as String),
  reason: json['reason'] as String?,
  status:
      $enumDecodeNullable(_$LeaveStatusEnumMap, json['status']) ??
      LeaveStatus.pending,
  approvedBy: (json['approved_by'] as num?)?.toInt(),
);

Map<String, dynamic> _$LeaveToJson(Leave instance) => <String, dynamic>{
  'leave_id': instance.leaveId,
  'employee_id': instance.employeeId,
  'leave_type': _$LeaveTypeEnumMap[instance.leaveType]!,
  'start_date': instance.startDate?.toIso8601String(),
  'end_date': instance.endDate?.toIso8601String(),
  'reason': instance.reason,
  'status': _$LeaveStatusEnumMap[instance.status]!,
  'approved_by': instance.approvedBy,
};

const _$LeaveTypeEnumMap = {
  LeaveType.sick: 'Sick',
  LeaveType.casual: 'Casual',
  LeaveType.earned: 'Earned',
  LeaveType.unpaid: 'Unpaid',
};

const _$LeaveStatusEnumMap = {
  LeaveStatus.pending: 'Pending',
  LeaveStatus.approved: 'Approved',
  LeaveStatus.rejected: 'Rejected',
};
