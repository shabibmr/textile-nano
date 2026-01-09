import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/branch.dart' as entity;

part 'branch.g.dart';

@JsonSerializable()
class Branch {
  @JsonKey(name: 'branch_id')
  final int? branchId;

  @JsonKey(name: 'company_id')
  final int? companyId;

  @JsonKey(name: 'branch_name')
  final String? branchName;

  @JsonKey(name: 'branch_code')
  final String? branchCode;

  @JsonKey(name: 'address')
  final String? address;

  @JsonKey(name: 'gstin')
  final String? gstin;

  @JsonKey(name: 'is_active')
  final bool? isActive;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  const Branch({
    this.branchId,
    this.companyId,
    this.branchName,
    this.branchCode,
    this.address,
    this.gstin,
    this.isActive,
    this.createdAt,
  });

  factory Branch.fromJson(Map<String, dynamic> json) => _$BranchFromJson(json);

  Map<String, dynamic> toJson() => _$BranchToJson(this);

  Branch copyWith({
    int? branchId,
    int? companyId,
    String? branchName,
    String? branchCode,
    String? address,
    String? gstin,
    bool? isActive,
    String? createdAt,
  }) {
    return Branch(
      branchId: branchId ?? this.branchId,
      companyId: companyId ?? this.companyId,
      branchName: branchName ?? this.branchName,
      branchCode: branchCode ?? this.branchCode,
      address: address ?? this.address,
      gstin: gstin ?? this.gstin,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert data model to domain entity
  entity.Branch toEntity() {
    return entity.Branch(
      id: branchId,
      companyId: companyId ?? 0,
      branchName: branchName ?? '',
      branchCode: branchCode,
      address: address,
      gstin: gstin,
      isActive: isActive ?? true,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) : null,
    );
  }

  /// Convert domain entity to data model
  factory Branch.fromEntity(entity.Branch branch) {
    return Branch(
      branchId: branch.id,
      companyId: branch.companyId,
      branchName: branch.branchName,
      branchCode: branch.branchCode,
      address: branch.address,
      gstin: branch.gstin,
      isActive: branch.isActive,
      createdAt: branch.createdAt?.toIso8601String(),
    );
  }
}
