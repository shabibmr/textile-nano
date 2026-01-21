part of 'sales_bloc.dart';

abstract class SalesEvent extends Equatable {
  const SalesEvent();

  @override
  List<Object?> get props => [];
}

// ======================================================================
// SALES ORDER EVENTS
// ======================================================================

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

// ======================================================================
// SALES INVOICE EVENTS
// ======================================================================

class LoadSalesInvoicesEvent extends SalesEvent {
  const LoadSalesInvoicesEvent();
}

class LoadSalesInvoiceEvent extends SalesEvent {
  final String id;
  const LoadSalesInvoiceEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateSalesInvoiceEvent extends SalesEvent {
  final SalesInvoice invoice;
  const CreateSalesInvoiceEvent(this.invoice);

  @override
  List<Object?> get props => [invoice];
}

class UpdateSalesInvoiceEvent extends SalesEvent {
  final SalesInvoice invoice;
  const UpdateSalesInvoiceEvent(this.invoice);

  @override
  List<Object?> get props => [invoice];
}

class DeleteSalesInvoiceEvent extends SalesEvent {
  final String id;
  const DeleteSalesInvoiceEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class PostSalesInvoiceEvent extends SalesEvent {
  final String id;
  const PostSalesInvoiceEvent(this.id);

  @override
  List<Object?> get props => [id];
}
