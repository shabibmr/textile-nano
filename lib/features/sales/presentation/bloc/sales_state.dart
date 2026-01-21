part of 'sales_bloc.dart';

abstract class SalesState extends Equatable {
  const SalesState();

  @override
  List<Object?> get props => [];
}

class SalesInitial extends SalesState {}

class SalesLoading extends SalesState {}

// ======================================================================
// SALES ORDER STATES
// ======================================================================

class SalesLoaded extends SalesState {
  final List<SalesOrder> orders;

  const SalesLoaded({required this.orders});

  @override
  List<Object?> get props => [orders];
}

// ======================================================================
// SALES INVOICE STATES
// ======================================================================

class SalesInvoicesLoaded extends SalesState {
  final List<SalesInvoice> invoices;

  const SalesInvoicesLoaded({required this.invoices});

  @override
  List<Object?> get props => [invoices];
}

class SalesInvoiceLoaded extends SalesState {
  final SalesInvoice invoice;

  const SalesInvoiceLoaded({required this.invoice});

  @override
  List<Object?> get props => [invoice];
}

// ======================================================================
// COMMON STATES
// ======================================================================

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
