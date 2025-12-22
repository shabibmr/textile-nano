import 'package:equatable/equatable.dart';

/// Domain entity representing tax configuration
class TaxMaster extends Equatable {
  final int? id;
  final String? taxName;
  final String? taxType;
  final double? taxRate;
  final double? cgstRate;
  final double? sgstRate;
  final double? igstRate;
  final double? cessRate;
  final bool isActive;

  const TaxMaster({
    this.id,
    this.taxName,
    this.taxType,
    this.taxRate,
    this.cgstRate,
    this.sgstRate,
    this.igstRate,
    this.cessRate,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [
        id,
        taxName,
        taxType,
        taxRate,
        cgstRate,
        sgstRate,
        igstRate,
        cessRate,
        isActive,
      ];

  TaxMaster copyWith({
    int? id,
    String? taxName,
    String? taxType,
    double? taxRate,
    double? cgstRate,
    double? sgstRate,
    double? igstRate,
    double? cessRate,
    bool? isActive,
  }) {
    return TaxMaster(
      id: id ?? this.id,
      taxName: taxName ?? this.taxName,
      taxType: taxType ?? this.taxType,
      taxRate: taxRate ?? this.taxRate,
      cgstRate: cgstRate ?? this.cgstRate,
      sgstRate: sgstRate ?? this.sgstRate,
      igstRate: igstRate ?? this.igstRate,
      cessRate: cessRate ?? this.cessRate,
      isActive: isActive ?? this.isActive,
    );
  }
}
