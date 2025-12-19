part of 'sales_bloc.dart';

abstract class SalesEvent extends Equatable {
  const SalesEvent();

  @override
  List<Object?> get props => [];
}

class LoadSalesOrdersEvent extends SalesEvent {
  const LoadSalesOrdersEvent();
}

class CreateSalesOrderEvent extends SalesEvent {
  final SalesOrder order;
  const CreateSalesOrderEvent(this.order);

  @override
  List<Object?> get props => [order];
}

class UpdateSalesOrderStatusEvent extends SalesEvent {
  final SalesOrder order;
  const UpdateSalesOrderStatusEvent(this.order);

  @override
  List<Object?> get props => [order];
}

class DeleteSalesOrderEvent extends SalesEvent {
  final String id;
  const DeleteSalesOrderEvent(this.id);

  @override
  List<Object?> get props => [id];
}
