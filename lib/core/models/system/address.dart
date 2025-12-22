import 'package:json_annotation/json_annotation.dart';

part 'address.g.dart';

enum EntityType {
  @JsonValue('Company')
  company,
  @JsonValue('User')
  user,
  @JsonValue('Contact')
  contact,
  @JsonValue('Godown')
  godown,
}

@JsonSerializable()
class Address {
  @JsonKey(name: 'address_id')
  final int? addressId;

  @JsonKey(name: 'entity_type')
  final EntityType entityType;

  @JsonKey(name: 'entity_id')
  final int entityId;

  @JsonKey(name: 'address_line_1')
  final String? addressLine1;

  @JsonKey(name: 'address_line_2')
  final String? addressLine2;

  @JsonKey(name: 'city')
  final String? city;

  @JsonKey(name: 'state')
  final String? state;

  @JsonKey(name: 'country')
  final String? country;

  @JsonKey(name: 'zip_code')
  final String? zipCode;

  @JsonKey(name: 'is_default')
  final bool isDefault;

  const Address({
    this.addressId,
    required this.entityType,
    required this.entityId,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.country,
    this.zipCode,
    this.isDefault = false,
  });

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);

  Map<String, dynamic> toJson() => _$AddressToJson(this);

  Address copyWith({
    int? addressId,
    EntityType? entityType,
    int? entityId,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? state,
    String? country,
    String? zipCode,
    bool? isDefault,
  }) {
    return Address(
      addressId: addressId ?? this.addressId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      zipCode: zipCode ?? this.zipCode,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
