import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/company.dart' as entity;

part 'company.g.dart';

@JsonSerializable()
class Company {
  @JsonKey(name: 'company_id')
  final int? companyId;

  @JsonKey(name: 'company_name')
  final String? companyName;

  @JsonKey(name: 'legal_name')
  final String? legalName;

  @JsonKey(name: 'address')
  final String? address;

  @JsonKey(name: 'gstin')
  final String? gstin;

  @JsonKey(name: 'pan')
  final String? pan;

  @JsonKey(name: 'logo')
  final String? logo;

  @JsonKey(name: 'fiscal_year_start')
  final String? fiscalYearStart;

  @JsonKey(name: 'base_currency')
  final String? baseCurrency;

  @JsonKey(name: 'is_active')
  final bool? isActive;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  const Company({
    this.companyId,
    this.companyName,
    this.legalName,
    this.address,
    this.gstin,
    this.pan,
    this.logo,
    this.fiscalYearStart,
    this.baseCurrency,
    this.isActive,
    this.createdAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) =>
      _$CompanyFromJson(json);

  Map<String, dynamic> toJson() => _$CompanyToJson(this);

  Company copyWith({
    int? companyId,
    String? companyName,
    String? legalName,
    String? address,
    String? gstin,
    String? pan,
    String? logo,
    String? fiscalYearStart,
    String? baseCurrency,
    bool? isActive,
    String? createdAt,
  }) {
    return Company(
      companyId: companyId ?? this.companyId,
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

  /// Convert data model to domain entity
  entity.Company toEntity() {
    return entity.Company(
      id: companyId,
      companyName: companyName ?? '',
      legalName: legalName,
      address: address,
      gstin: gstin,
      pan: pan,
      logo: logo,
      fiscalYearStart:
          fiscalYearStart != null ? DateTime.tryParse(fiscalYearStart!) : null,
      baseCurrency: baseCurrency ?? 'INR',
      isActive: isActive ?? true,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) : null,
    );
  }

  /// Convert domain entity to data model
  factory Company.fromEntity(entity.Company company) {
    return Company(
      companyId: company.id,
      companyName: company.companyName,
      legalName: company.legalName,
      address: company.address,
      gstin: company.gstin,
      pan: company.pan,
      logo: company.logo,
      fiscalYearStart: company.fiscalYearStart?.toIso8601String().split('T')[0],
      baseCurrency: company.baseCurrency,
      isActive: company.isActive,
      createdAt: company.createdAt?.toIso8601String(),
    );
  }
}
