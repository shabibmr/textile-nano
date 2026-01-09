import 'package:equatable/equatable.dart';

/// Domain entity representing a branch
class Branch extends Equatable {
  final int? id;
  final int companyId;
  final String branchName;
  final String? branchCode;
  final String? address;
  final String? gstin;
  final bool isActive;
  final DateTime? createdAt;

  const Branch({
    this.id,
    required this.companyId,
    required this.branchName,
    this.branchCode,
    this.address,
    this.gstin,
    this.isActive = true,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        companyId,
        branchName,
        branchCode,
        address,
        gstin,
        isActive,
        createdAt,
      ];

  Branch copyWith({
    int? id,
    int? companyId,
    String? branchName,
    String? branchCode,
    String? address,
    String? gstin,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Branch(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      branchName: branchName ?? this.branchName,
      branchCode: branchCode ?? this.branchCode,
      address: address ?? this.address,
      gstin: gstin ?? this.gstin,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
