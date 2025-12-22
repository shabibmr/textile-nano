import 'package:json_annotation/json_annotation.dart';

part 'uom.g.dart';

@JsonSerializable()
class Uom {
  @JsonKey(name: 'uom_id')
  final int? uomId;

  @JsonKey(name: 'uom_name')
  final String uomName;

  @JsonKey(name: 'uom_symbol')
  final String? uomSymbol;

  @JsonKey(name: 'decimal_points')
  final int decimalPoints;

  const Uom({
    this.uomId,
    required this.uomName,
    this.uomSymbol,
    this.decimalPoints = 0,
  });

  factory Uom.fromJson(Map<String, dynamic> json) => _$UomFromJson(json);

  Map<String, dynamic> toJson() => _$UomToJson(this);

  Uom copyWith({
    int? uomId,
    String? uomName,
    String? uomSymbol,
    int? decimalPoints,
  }) {
    return Uom(
      uomId: uomId ?? this.uomId,
      uomName: uomName ?? this.uomName,
      uomSymbol: uomSymbol ?? this.uomSymbol,
      decimalPoints: decimalPoints ?? this.decimalPoints,
    );
  }
}
