import 'package:json_annotation/json_annotation.dart';

part 'brand.g.dart';

@JsonSerializable()
class Brand {
  @JsonKey(name: 'brand_id')
  final int? brandId;

  @JsonKey(name: 'brand_name')
  final String? brandName;

  @JsonKey(name: 'manufacturer')
  final String? manufacturer;

  const Brand({
    this.brandId,
    this.brandName,
    this.manufacturer,
  });

  factory Brand.fromJson(Map<String, dynamic> json) => _$BrandFromJson(json);

  Map<String, dynamic> toJson() => _$BrandToJson(this);

  Brand copyWith({
    int? brandId,
    String? brandName,
    String? manufacturer,
  }) {
    return Brand(
      brandId: brandId ?? this.brandId,
      brandName: brandName ?? this.brandName,
      manufacturer: manufacturer ?? this.manufacturer,
    );
  }
}
