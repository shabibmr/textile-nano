import 'package:json_annotation/json_annotation.dart';

part 'voucher_config.g.dart';

@JsonSerializable()
class VoucherConfig {
  @JsonKey(name: 'voucher_type_id')
  final int? voucherTypeId;

  @JsonKey(name: 'voucher_name')
  final String voucherName;

  @JsonKey(name: 'short_code')
  final String? shortCode;

  @JsonKey(name: 'number_series_prefix')
  final String? numberSeriesPrefix;

  @JsonKey(name: 'is_inventory_affecting')
  final bool isInventoryAffecting;

  @JsonKey(name: 'is_accounting_affecting')
  final bool isAccountingAffecting;

  @JsonKey(name: 'default_print_layout')
  final String? defaultPrintLayout;

  const VoucherConfig({
    this.voucherTypeId,
    required this.voucherName,
    this.shortCode,
    this.numberSeriesPrefix,
    this.isInventoryAffecting = false,
    this.isAccountingAffecting = false,
    this.defaultPrintLayout,
  });

  factory VoucherConfig.fromJson(Map<String, dynamic> json) =>
      _$VoucherConfigFromJson(json);

  Map<String, dynamic> toJson() => _$VoucherConfigToJson(this);

  VoucherConfig copyWith({
    int? voucherTypeId,
    String? voucherName,
    String? shortCode,
    String? numberSeriesPrefix,
    bool? isInventoryAffecting,
    bool? isAccountingAffecting,
    String? defaultPrintLayout,
  }) {
    return VoucherConfig(
      voucherTypeId: voucherTypeId ?? this.voucherTypeId,
      voucherName: voucherName ?? this.voucherName,
      shortCode: shortCode ?? this.shortCode,
      numberSeriesPrefix: numberSeriesPrefix ?? this.numberSeriesPrefix,
      isInventoryAffecting: isInventoryAffecting ?? this.isInventoryAffecting,
      isAccountingAffecting:
          isAccountingAffecting ?? this.isAccountingAffecting,
      defaultPrintLayout: defaultPrintLayout ?? this.defaultPrintLayout,
    );
  }
}
