// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Branch _$BranchFromJson(Map<String, dynamic> json) => Branch(
  branchId: (json['branch_id'] as num?)?.toInt(),
  companyId: (json['company_id'] as num?)?.toInt(),
  branchName: json['branch_name'] as String?,
  branchCode: json['branch_code'] as String?,
  address: json['address'] as String?,
  gstin: json['gstin'] as String?,
  isActive: json['is_active'] as bool?,
  createdAt: json['created_at'] as String?,
);

Map<String, dynamic> _$BranchToJson(Branch instance) => <String, dynamic>{
  'branch_id': instance.branchId,
  'company_id': instance.companyId,
  'branch_name': instance.branchName,
  'branch_code': instance.branchCode,
  'address': instance.address,
  'gstin': instance.gstin,
  'is_active': instance.isActive,
  'created_at': instance.createdAt,
};
