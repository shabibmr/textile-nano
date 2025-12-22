// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Address _$AddressFromJson(Map<String, dynamic> json) => Address(
  addressId: (json['address_id'] as num?)?.toInt(),
  entityType: $enumDecode(_$EntityTypeEnumMap, json['entity_type']),
  entityId: (json['entity_id'] as num).toInt(),
  addressLine1: json['address_line_1'] as String?,
  addressLine2: json['address_line_2'] as String?,
  city: json['city'] as String?,
  state: json['state'] as String?,
  country: json['country'] as String?,
  zipCode: json['zip_code'] as String?,
  isDefault: json['is_default'] as bool? ?? false,
);

Map<String, dynamic> _$AddressToJson(Address instance) => <String, dynamic>{
  'address_id': instance.addressId,
  'entity_type': _$EntityTypeEnumMap[instance.entityType]!,
  'entity_id': instance.entityId,
  'address_line_1': instance.addressLine1,
  'address_line_2': instance.addressLine2,
  'city': instance.city,
  'state': instance.state,
  'country': instance.country,
  'zip_code': instance.zipCode,
  'is_default': instance.isDefault,
};

const _$EntityTypeEnumMap = {
  EntityType.company: 'Company',
  EntityType.user: 'User',
  EntityType.contact: 'Contact',
  EntityType.godown: 'Godown',
};
