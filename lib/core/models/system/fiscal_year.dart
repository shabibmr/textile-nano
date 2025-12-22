import 'package:json_annotation/json_annotation.dart';

part 'fiscal_year.g.dart';

@JsonSerializable()
class FiscalYear {
  @JsonKey(name: 'fiscal_year_id')
  final int? fiscalYearId;

  @JsonKey(name: 'year_name')
  final String yearName;

  @JsonKey(name: 'start_date')
  final DateTime startDate;

  @JsonKey(name: 'end_date')
  final DateTime endDate;

  @JsonKey(name: 'is_active')
  final bool isActive;

  const FiscalYear({
    this.fiscalYearId,
    required this.yearName,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
  });

  factory FiscalYear.fromJson(Map<String, dynamic> json) =>
      _$FiscalYearFromJson(json);

  Map<String, dynamic> toJson() => _$FiscalYearToJson(this);

  FiscalYear copyWith({
    int? fiscalYearId,
    String? yearName,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
  }) {
    return FiscalYear(
      fiscalYearId: fiscalYearId ?? this.fiscalYearId,
      yearName: yearName ?? this.yearName,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
    );
  }
}
