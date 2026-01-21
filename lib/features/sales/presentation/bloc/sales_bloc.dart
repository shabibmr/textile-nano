import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/usecases/sales_usecases.dart';

part 'sales_event.dart';
part 'sales_state.dart';

class SalesBloc extends Bloc<SalesEvent, SalesState> {
  // Sales Order use cases
  final GetSalesOrders getSalesOrders;
  final CreateSalesOrder createSalesOrderUseCase;
  final UpdateSalesOrder updateSalesOrderUseCase;
  final DeleteSalesOrder deleteSalesOrderUseCase;

  // Sales Invoice use cases
  final GetSalesInvoices getSalesInvoices;
  final GetSalesInvoice getSalesInvoice;
  final CreateSalesInvoice createSalesInvoice;
  final UpdateSalesInvoice updateSalesInvoice;
  final DeleteSalesInvoice deleteSalesInvoice;
  final PostSalesInvoice postSalesInvoice;

  SalesBloc({
    required this.getSalesOrders,
    required this.createSalesOrderUseCase,
    required this.updateSalesOrderUseCase,
    required this.deleteSalesOrderUseCase,
    required this.getSalesInvoices,
    required this.getSalesInvoice,
    required this.createSalesInvoice,
    required this.updateSalesInvoice,
    required this.deleteSalesInvoice,
    required this.postSalesInvoice,
  }) : super(SalesInitial()) {
    // Sales Order event handlers
    on<LoadSalesOrdersEvent>(_onLoadSalesOrders);
    on<CreateSalesOrderEvent>(_onCreateSalesOrder);
    on<UpdateSalesOrderStatusEvent>(_onUpdateSalesOrder);
    on<DeleteSalesOrderEvent>(_onDeleteSalesOrder);

    // Sales Invoice event handlers
    on<LoadSalesInvoicesEvent>(_onLoadSalesInvoices);
    on<LoadSalesInvoiceEvent>(_onLoadSalesInvoice);
    on<CreateSalesInvoiceEvent>(_onCreateSalesInvoice);
    on<UpdateSalesInvoiceEvent>(_onUpdateSalesInvoice);
    on<DeleteSalesInvoiceEvent>(_onDeleteSalesInvoice);
    on<PostSalesInvoiceEvent>(_onPostSalesInvoice);
  }

  // ======================================================================
  // SALES ORDER HANDLERS
  // ======================================================================

  Future<void> _onLoadSalesOrders(
    LoadSalesOrdersEvent event,
    Emitter<SalesState> emit,
  ) async {
    emit(SalesLoading());
    final result = await getSalesOrders();
    result.fold(
      (failure) => emit(SalesError(failure.message)),
      (orders) => emit(SalesLoaded(orders: orders)),
    );
  }

  Future<void> _onCreateSalesOrder(
    CreateSalesOrderEvent event,
    Emitter<SalesState> emit,
  ) async {
    emit(SalesLoading());
    final result = await createSalesOrderUseCase(event.order);
    result.fold((failure) => emit(SalesError(failure.message)), (_) {
      emit(const SalesOperationSuccess('Sales Order created successfully'));
      add(const LoadSalesOrdersEvent());
    });
  }

  Future<void> _onUpdateSalesOrder(
    UpdateSalesOrderStatusEvent event,
    Emitter<SalesState> emit,
  ) async {
    final result = await updateSalesOrderUseCase(event.order);
    result.fold(
      (failure) => emit(SalesError(failure.message)),
      (_) => add(const LoadSalesOrdersEvent()),
    );
  }

  Future<void> _onDeleteSalesOrder(
    DeleteSalesOrderEvent event,
    Emitter<SalesState> emit,
  ) async {
    final result = await deleteSalesOrderUseCase(event.id);
    result.fold(
      (failure) => emit(SalesError(failure.message)),
      (_) => add(const LoadSalesOrdersEvent()),
    );
  }

  // ======================================================================
  // SALES INVOICE HANDLERS
  // ======================================================================

  Future<void> _onLoadSalesInvoices(
    LoadSalesInvoicesEvent event,
    Emitter<SalesState> emit,
  ) async {
    emit(SalesLoading());
    final result = await getSalesInvoices();
    result.fold(
      (failure) => emit(SalesError(failure.message)),
      (invoices) => emit(SalesInvoicesLoaded(invoices: invoices)),
    );
  }

  Future<void> _onLoadSalesInvoice(
    LoadSalesInvoiceEvent event,
    Emitter<SalesState> emit,
  ) async {
    emit(SalesLoading());
    final result = await getSalesInvoice(event.id);
    result.fold(
      (failure) => emit(SalesError(failure.message)),
      (invoice) => emit(SalesInvoiceLoaded(invoice: invoice)),
    );
  }

  Future<void> _onCreateSalesInvoice(
    CreateSalesInvoiceEvent event,
    Emitter<SalesState> emit,
  ) async {
    emit(SalesLoading());
    final result = await createSalesInvoice(event.invoice);
    result.fold((failure) => emit(SalesError(failure.message)), (_) {
      emit(const SalesOperationSuccess('Sales Invoice created successfully'));
      add(const LoadSalesInvoicesEvent());
    });
  }

  Future<void> _onUpdateSalesInvoice(
    UpdateSalesInvoiceEvent event,
    Emitter<SalesState> emit,
  ) async {
    emit(SalesLoading());
    final result = await updateSalesInvoice(event.invoice);
    result.fold((failure) => emit(SalesError(failure.message)), (_) {
      emit(const SalesOperationSuccess('Sales Invoice updated successfully'));
      add(const LoadSalesInvoicesEvent());
    });
  }

  Future<void> _onDeleteSalesInvoice(
    DeleteSalesInvoiceEvent event,
    Emitter<SalesState> emit,
  ) async {
    final result = await deleteSalesInvoice(event.id);
    result.fold((failure) => emit(SalesError(failure.message)), (_) {
      emit(const SalesOperationSuccess('Sales Invoice deleted successfully'));
      add(const LoadSalesInvoicesEvent());
    });
  }

  Future<void> _onPostSalesInvoice(
    PostSalesInvoiceEvent event,
    Emitter<SalesState> emit,
  ) async {
    emit(SalesLoading());
    final result = await postSalesInvoice(event.id);
    result.fold((failure) => emit(SalesError(failure.message)), (_) {
      emit(
        const SalesOperationSuccess(
          'Sales Invoice posted successfully. Stock updated!',
        ),
      );
      add(const LoadSalesInvoicesEvent());
    });
  }
}
