import 'package:equatable/equatable.dart';

/// Domain entity representing a warehouse/storage location
class Godown extends Equatable {
  final int? id;
  final String? godownName;
  final String? address;
  final String? contactPerson;
  final String? contactNumber;
  final bool isDefault;
  final bool isActive;
  final bool isProductionUnit;
  final bool isProfitCentre;

  const Godown({
    this.id,
    this.godownName,
    this.address,
    this.contactPerson,
    this.contactNumber,
    this.isDefault = false,
    this.isActive = true,
    this.isProductionUnit = false,
    this.isProfitCentre = false,
  });

  @override
  List<Object?> get props => [
        id,
        godownName,
        address,
        contactPerson,
        contactNumber,
        isDefault,
        isActive,
        isProductionUnit,
        isProfitCentre,
      ];

  Godown copyWith({
    int? id,
    String? godownName,
    String? address,
    String? contactPerson,
    String? contactNumber,
    bool? isDefault,
    bool? isActive,
    bool? isProductionUnit,
    bool? isProfitCentre,
  }) {
    return Godown(
      id: id ?? this.id,
      godownName: godownName ?? this.godownName,
      address: address ?? this.address,
      contactPerson: contactPerson ?? this.contactPerson,
      contactNumber: contactNumber ?? this.contactNumber,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      isProductionUnit: isProductionUnit ?? this.isProductionUnit,
      isProfitCentre: isProfitCentre ?? this.isProfitCentre,
    );
  }
}
