// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'godown.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Godown _$GodownFromJson(Map<String, dynamic> json) => Godown(
  godownId: (json['godown_id'] as num?)?.toInt(),
  godownName: json['godown_name'] as String?,
  address: json['address'] as String?,
  contactPerson: json['contact_person'] as String?,
  contactNumber: json['contact_number'] as String?,
  isDefault: json['is_default'] as bool? ?? false,
  isActive: json['is_active'] as bool? ?? true,
  locationName: json['location_name'] as String?,
  isProductionUnit: json['is_production_unit'] as bool? ?? false,
  isProfitCentre: json['is_profit_centre'] as bool? ?? false,
);

Map<String, dynamic> _$GodownToJson(Godown instance) => <String, dynamic>{
  'godown_id': instance.godownId,
  'godown_name': instance.godownName,
  'address': instance.address,
  'contact_person': instance.contactPerson,
  'contact_number': instance.contactNumber,
  'is_default': instance.isDefault,
  'is_active': instance.isActive,
  'location_name': instance.locationName,
  'is_production_unit': instance.isProductionUnit,
  'is_profit_centre': instance.isProfitCentre,
};
