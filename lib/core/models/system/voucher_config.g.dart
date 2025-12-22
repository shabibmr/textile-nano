// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voucher_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VoucherConfig _$VoucherConfigFromJson(Map<String, dynamic> json) =>
    VoucherConfig(
      voucherTypeId: (json['voucher_type_id'] as num?)?.toInt(),
      voucherName: json['voucher_name'] as String,
      shortCode: json['short_code'] as String?,
      numberSeriesPrefix: json['number_series_prefix'] as String?,
      isInventoryAffecting: json['is_inventory_affecting'] as bool? ?? false,
      isAccountingAffecting: json['is_accounting_affecting'] as bool? ?? false,
      defaultPrintLayout: json['default_print_layout'] as String?,
    );

Map<String, dynamic> _$VoucherConfigToJson(VoucherConfig instance) =>
    <String, dynamic>{
      'voucher_type_id': instance.voucherTypeId,
      'voucher_name': instance.voucherName,
      'short_code': instance.shortCode,
      'number_series_prefix': instance.numberSeriesPrefix,
      'is_inventory_affecting': instance.isInventoryAffecting,
      'is_accounting_affecting': instance.isAccountingAffecting,
      'default_print_layout': instance.defaultPrintLayout,
    };
