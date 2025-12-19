part of 'sales_bloc.dart';

abstract class SalesState extends Equatable {
  const SalesState();

  @override
  List<Object?> get props => [];
}

class SalesInitial extends SalesState {}

class SalesLoading extends SalesState {}

class SalesLoaded extends SalesState {
  final List<SalesOrder> orders;

  const SalesLoaded({required this.orders});

  @override
  List<Object?> get props => [orders];
}

class SalesOperationSuccess extends SalesState {
  final String message;
  const SalesOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class SalesError extends SalesState {
  final String message;
  const SalesError(this.message);

  @override
  List<Object?> get props => [message];
}
