// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactModel _$ContactModelFromJson(Map<String, dynamic> json) => ContactModel(
  id: json['id'] as String,
  name: json['name'] as String,
  type: $enumDecode(_$ContactTypeEnumMap, json['type']),
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  address: json['address'] as String?,
  city: json['city'] as String?,
  taxId: json['taxId'] as String?,
  outstandingBalance: (json['outstandingBalance'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$ContactModelToJson(ContactModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$ContactTypeEnumMap[instance.type]!,
      'email': instance.email,
      'phone': instance.phone,
      'address': instance.address,
      'city': instance.city,
      'taxId': instance.taxId,
      'outstandingBalance': instance.outstandingBalance,
    };

const _$ContactTypeEnumMap = {
  ContactType.customer: 'customer',
  ContactType.supplier: 'supplier',
  ContactType.lead: 'lead',
};
