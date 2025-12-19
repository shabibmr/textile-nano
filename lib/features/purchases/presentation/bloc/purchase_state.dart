import 'package:equatable/equatable.dart';
import '../../domain/entities/purchase_order.dart';

abstract class PurchaseState extends Equatable {
  const PurchaseState();

  @override
  List<Object?> get props => [];
}

class PurchaseInitial extends PurchaseState {}

class PurchaseLoading extends PurchaseState {}

class PurchaseLoaded extends PurchaseState {
  final List<PurchaseOrder> orders;
  const PurchaseLoaded(this.orders);

  @override
  List<Object?> get props => [orders];
}

class PurchaseError extends PurchaseState {
  final String message;
  const PurchaseError(this.message);

  @override
  List<Object?> get props => [message];
}

class PurchaseSuccess extends PurchaseState {
  final String message;
  const PurchaseSuccess(this.message);

  @override
  List<Object?> get props => [message];
}
