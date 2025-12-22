import 'package:json_annotation/json_annotation.dart';

part 'godown.g.dart';

@JsonSerializable()
class Godown {
  @JsonKey(name: 'godown_id')
  final int? godownId;

  @JsonKey(name: 'godown_name')
  final String? godownName;

  @JsonKey(name: 'location_name')
  final String? locationName;

  @JsonKey(name: 'is_production_unit')
  final bool isProductionUnit;

  @JsonKey(name: 'is_profit_centre')
  final bool isProfitCentre;

  const Godown({
    this.godownId,
    this.godownName,
    this.locationName,
    this.isProductionUnit = false,
    this.isProfitCentre = false,
  });

  factory Godown.fromJson(Map<String, dynamic> json) => _$GodownFromJson(json);

  Map<String, dynamic> toJson() => _$GodownToJson(this);

  Godown copyWith({
    int? godownId,
    String? godownName,
    String? locationName,
    bool? isProductionUnit,
    bool? isProfitCentre,
  }) {
    return Godown(
      godownId: godownId ?? this.godownId,
      godownName: godownName ?? this.godownName,
      locationName: locationName ?? this.locationName,
      isProductionUnit: isProductionUnit ?? this.isProductionUnit,
      isProfitCentre: isProfitCentre ?? this.isProfitCentre,
    );
  }
}
