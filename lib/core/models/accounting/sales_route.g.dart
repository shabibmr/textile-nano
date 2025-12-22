// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesRoute _$SalesRouteFromJson(Map<String, dynamic> json) => SalesRoute(
  routeId: (json['route_id'] as num?)?.toInt(),
  routeName: json['route_name'] as String,
  salesmanId: (json['salesman_id'] as num?)?.toInt(),
  description: json['description'] as String?,
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$SalesRouteToJson(SalesRoute instance) =>
    <String, dynamic>{
      'route_id': instance.routeId,
      'route_name': instance.routeName,
      'salesman_id': instance.salesmanId,
      'description': instance.description,
      'is_active': instance.isActive,
    };
