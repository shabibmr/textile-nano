import 'package:json_annotation/json_annotation.dart';
import 'uom.dart';

part 'uom_conversion.g.dart';

@JsonSerializable()
class UomConversion {
  @JsonKey(name: 'conversion_id')
  final int? conversionId;

  @JsonKey(
    name: 'from_uom_id',
    fromJson: _fromUomFromJson,
    toJson: _fromUomToJson,
  )
  final Uom? fromUom;

  @JsonKey(
    name: 'to_uom_id',
    fromJson: _toUomFromJson,
    toJson: _toUomToJson,
  )
  final Uom? toUom;

  @JsonKey(name: 'conversion_factor')
  final double? conversionFactor;

  const UomConversion({
    this.conversionId,
    this.fromUom,
    this.toUom,
    this.conversionFactor,
  });

  // JSON converter helpers
  static Uom? _fromUomFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Uom.fromJson(json);
    if (json is int) return Uom(uomId: json, uomName: '', decimalPoints: 0);
    return null;
  }

  static dynamic _fromUomToJson(Uom? uom) => uom?.uomId;

  static Uom? _toUomFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Uom.fromJson(json);
    if (json is int) return Uom(uomId: json, uomName: '', decimalPoints: 0);
    return null;
  }

  static dynamic _toUomToJson(Uom? uom) => uom?.uomId;

  factory UomConversion.fromJson(Map<String, dynamic> json) =>
      _$UomConversionFromJson(json);

  Map<String, dynamic> toJson() => _$UomConversionToJson(this);

  UomConversion copyWith({
    int? conversionId,
    Uom? fromUom,
    Uom? toUom,
    double? conversionFactor,
  }) {
    return UomConversion(
      conversionId: conversionId ?? this.conversionId,
      fromUom: fromUom ?? this.fromUom,
      toUom: toUom ?? this.toUom,
      conversionFactor: conversionFactor ?? this.conversionFactor,
    );
  }
}
