import 'package:json_annotation/json_annotation.dart';

part 'sales_route.g.dart';

@JsonSerializable()
class SalesRoute {
  @JsonKey(name: 'route_id')
  final int? routeId;

  @JsonKey(name: 'route_name')
  final String routeName;

  @JsonKey(name: 'salesman_id')
  final int? salesmanId;

  @JsonKey(name: 'description')
  final String? description;

  @JsonKey(name: 'is_active')
  final bool isActive;

  const SalesRoute({
    this.routeId,
    required this.routeName,
    this.salesmanId,
    this.description,
    this.isActive = true,
  });

  factory SalesRoute.fromJson(Map<String, dynamic> json) =>
      _$SalesRouteFromJson(json);

  Map<String, dynamic> toJson() => _$SalesRouteToJson(this);

  SalesRoute copyWith({
    int? routeId,
    String? routeName,
    int? salesmanId,
    String? description,
    bool? isActive,
  }) {
    return SalesRoute(
      routeId: routeId ?? this.routeId,
      routeName: routeName ?? this.routeName,
      salesmanId: salesmanId ?? this.salesmanId,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }
}
