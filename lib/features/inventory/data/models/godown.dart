import 'package:json_annotation/json_annotation.dart';

part 'godown.g.dart';

@JsonSerializable()
class Godown {
  @JsonKey(name: 'godown_id')
  final int? godownId;

  @JsonKey(name: 'godown_name')
  final String? godownName;

  @JsonKey(name: 'address')
  final String? address;

  @JsonKey(name: 'contact_person')
  final String? contactPerson;

  @JsonKey(name: 'contact_number')
  final String? contactNumber;

  @JsonKey(name: 'is_default')
  final bool isDefault;

  @JsonKey(name: 'is_active')
  final bool isActive;

  @JsonKey(name: 'location_name')
  final String? locationName;

  @JsonKey(name: 'is_production_unit')
  final bool isProductionUnit;

  @JsonKey(name: 'is_profit_centre')
  final bool isProfitCentre;

  const Godown({
    this.godownId,
    this.godownName,
    this.address,
    this.contactPerson,
    this.contactNumber,
    this.isDefault = false,
    this.isActive = true,
    this.locationName,
    this.isProductionUnit = false,
    this.isProfitCentre = false,
  });

  factory Godown.fromJson(Map<String, dynamic> json) => _$GodownFromJson(json);

  Map<String, dynamic> toJson() => _$GodownToJson(this);

  Godown copyWith({
    int? godownId,
    String? godownName,
    String? address,
    String? contactPerson,
    String? contactNumber,
    bool? isDefault,
    bool? isActive,
    String? locationName,
    bool? isProductionUnit,
    bool? isProfitCentre,
  }) {
    return Godown(
      godownId: godownId ?? this.godownId,
      godownName: godownName ?? this.godownName,
      address: address ?? this.address,
      contactPerson: contactPerson ?? this.contactPerson,
      contactNumber: contactNumber ?? this.contactNumber,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      locationName: locationName ?? this.locationName,
      isProductionUnit: isProductionUnit ?? this.isProductionUnit,
      isProfitCentre: isProfitCentre ?? this.isProfitCentre,
    );
  }
}
