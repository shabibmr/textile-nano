import 'package:equatable/equatable.dart';

enum ContactType {
  customer,
  supplier,
  lead;

  String get displayName {
    switch (this) {
      case ContactType.customer:
        return 'Customer';
      case ContactType.supplier:
        return 'Supplier';
      case ContactType.lead:
        return 'Lead';
    }
  }
}

class Contact extends Equatable {
  final String id;
  final String name;
  final ContactType type;
  final String? email;
  final String? phone;
  final String? address;
  final String? city;
  final String? taxId;
  final double outstandingBalance;

  const Contact({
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

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    email,
    phone,
    address,
    city,
    taxId,
    outstandingBalance,
  ];
}
