import '../../domain/entities/uom.dart';

class UomModel {
  final String id;
  final String name;
  final String symbol;

  UomModel({required this.id, required this.name, required this.symbol});

  Uom toEntity() {
    return Uom(id: id, name: name, symbol: symbol);
  }

  factory UomModel.fromEntity(Uom uom) {
    return UomModel(id: uom.id, name: uom.name, symbol: uom.symbol);
  }

  factory UomModel.fromJson(Map<String, dynamic> json) {
    return UomModel(
      id: json['id'] as String,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'symbol': symbol};
  }
}
