import 'package:equatable/equatable.dart';

/// Domain entity representing a Unit of Measure
class Uom extends Equatable {
  final int? id;
  final String name;
  final String symbol;
  final int decimalPoints;

  const Uom({
    this.id,
    required this.name,
    required this.symbol,
    this.decimalPoints = 2,
  });

  @override
  List<Object?> get props => [id, name, symbol, decimalPoints];

  Uom copyWith({
    int? id,
    String? name,
    String? symbol,
    int? decimalPoints,
  }) {
    return Uom(
      id: id ?? this.id,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      decimalPoints: decimalPoints ?? this.decimalPoints,
    );
  }
}
