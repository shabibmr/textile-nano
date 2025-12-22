import 'package:equatable/equatable.dart';

/// Domain entity representing a brand
class Brand extends Equatable {
  final int? id;
  final String? name;

  const Brand({
    this.id,
    this.name,
  });

  @override
  List<Object?> get props => [id, name];

  Brand copyWith({
    int? id,
    String? name,
  }) {
    return Brand(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}
