import 'package:equatable/equatable.dart';

class Uom extends Equatable {
  final String id;
  final String name;
  final String symbol;

  const Uom({required this.id, required this.name, required this.symbol});

  @override
  List<Object?> get props => [id, name, symbol];
}
