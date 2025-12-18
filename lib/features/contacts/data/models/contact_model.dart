import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/contact.dart';

part 'contact_model.g.dart';

@JsonSerializable()
class ContactModel {
  final String id;
  final String name;
  final ContactType type;
  final String? email;
  final String? phone;
  final String? address;
  final String? city;
  final String? taxId;
  final double outstandingBalance;

  ContactModel({
    required this.id,
    required this.name,
    required this.type,
    this.email,
    this.phone,
    this.address,
    this.city,
    this.taxId,
    this.outstandingBalance = 0.0,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) =>
      _$ContactModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContactModelToJson(this);

  factory ContactModel.fromEntity(Contact contact) {
    return ContactModel(
      id: contact.id,
      name: contact.name,
      type: contact.type,
      email: contact.email,
      phone: contact.phone,
      address: contact.address,
      city: contact.city,
      taxId: contact.taxId,
      outstandingBalance: contact.outstandingBalance,
    );
  }

  Contact toEntity() {
    return Contact(
      id: id,
      name: name,
      type: type,
      email: email,
      phone: phone,
      address: address,
      city: city,
      taxId: taxId,
      outstandingBalance: outstandingBalance,
    );
  }
}
