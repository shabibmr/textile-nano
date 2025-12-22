// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Contact _$ContactFromJson(Map<String, dynamic> json) => Contact(
  contactId: (json['contact_id'] as num?)?.toInt(),
  contactName: json['contact_name'] as String?,
  contactType:
      $enumDecodeNullable(_$ContactTypeEnumMap, json['contact_type']) ??
      ContactType.customer,
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  gstin: json['gstin'] as String?,
  creditLimit: (json['credit_limit'] as num?)?.toDouble(),
  priceListId: (json['price_list_id'] as num?)?.toInt(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ContactToJson(Contact instance) => <String, dynamic>{
  'contact_id': instance.contactId,
  'contact_name': instance.contactName,
  'contact_type': _$ContactTypeEnumMap[instance.contactType]!,
  'email': instance.email,
  'phone': instance.phone,
  'gstin': instance.gstin,
  'credit_limit': instance.creditLimit,
  'price_list_id': instance.priceListId,
  'created_at': instance.createdAt?.toIso8601String(),
};

const _$ContactTypeEnumMap = {
  ContactType.customer: 'Customer',
  ContactType.vendor: 'Vendor',
  ContactType.both: 'Both',
};
