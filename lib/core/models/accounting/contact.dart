import 'package:json_annotation/json_annotation.dart';

part 'contact.g.dart';

enum ContactType {
  @JsonValue('Customer')
  customer,
  @JsonValue('Vendor')
  vendor,
  @JsonValue('Both')
  both,
}

@JsonSerializable()
class Contact {
  @JsonKey(name: 'contact_id')
  final int? contactId;

  @JsonKey(name: 'contact_name')
  final String? contactName;

  @JsonKey(name: 'contact_type')
  final ContactType contactType;

  @JsonKey(name: 'email')
  final String? email;

  @JsonKey(name: 'phone')
  final String? phone;

  @JsonKey(name: 'gstin')
  final String? gstin;

  @JsonKey(name: 'credit_limit')
  final double? creditLimit;

  @JsonKey(name: 'price_list_id')
  final int? priceListId;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  const Contact({
    this.contactId,
    this.contactName,
    this.contactType = ContactType.customer,
    this.email,
    this.phone,
    this.gstin,
    this.creditLimit,
    this.priceListId,
    this.createdAt,
  });

  factory Contact.fromJson(Map<String, dynamic> json) =>
      _$ContactFromJson(json);

  Map<String, dynamic> toJson() => _$ContactToJson(this);

  Contact copyWith({
    int? contactId,
    String? contactName,
    ContactType? contactType,
    String? email,
    String? phone,
    String? gstin,
    double? creditLimit,
    int? priceListId,
    DateTime? createdAt,
  }) {
    return Contact(
      contactId: contactId ?? this.contactId,
      contactName: contactName ?? this.contactName,
      contactType: contactType ?? this.contactType,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gstin: gstin ?? this.gstin,
      creditLimit: creditLimit ?? this.creditLimit,
      priceListId: priceListId ?? this.priceListId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
