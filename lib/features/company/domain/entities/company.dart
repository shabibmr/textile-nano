import 'package:equatable/equatable.dart';

/// Domain entity representing a company
///
/// This is separate from the data model and contains only business logic
class Company extends Equatable {
  final int? id;
  final String companyName;
  final String? legalName;
  final String? address;
  final String? gstin;
  final String? pan;
  final String? logo;
  final DateTime? fiscalYearStart;
  final String baseCurrency;
  final bool isActive;
  final DateTime? createdAt;

  const Company({
    this.id,
    required this.companyName,
    this.legalName,
    this.address,
    this.gstin,
    this.pan,
    this.logo,
    this.fiscalYearStart,
    this.baseCurrency = 'INR',
    this.isActive = true,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        companyName,
        legalName,
        address,
        gstin,
        pan,
        logo,
        fiscalYearStart,
        baseCurrency,
        isActive,
        createdAt,
      ];

  Company copyWith({
    int? id,
    String? companyName,
    String? legalName,
    String? address,
    String? gstin,
    String? pan,
    String? logo,
    DateTime? fiscalYearStart,
    String? baseCurrency,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Company(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      legalName: legalName ?? this.legalName,
      address: address ?? this.address,
      gstin: gstin ?? this.gstin,
      pan: pan ?? this.pan,
      logo: logo ?? this.logo,
      fiscalYearStart: fiscalYearStart ?? this.fiscalYearStart,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
