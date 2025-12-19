import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/usecases/sales_usecases.dart';

part 'sales_event.dart';
part 'sales_state.dart';

@injectable
class SalesBloc extends Bloc<SalesEvent, SalesState> {
  final GetSalesOrders getSalesOrders;
  final CreateSalesOrder createSalesOrderUseCase;
  final UpdateSalesOrder updateSalesOrderUseCase;
  final DeleteSalesOrder deleteSalesOrderUseCase;

  SalesBloc({
    required this.getSalesOrders,
    required this.createSalesOrderUseCase,
    required this.updateSalesOrderUseCase,
    required this.deleteSalesOrderUseCase,
  }) : super(SalesInitial()) {
    on<LoadSalesOrdersEvent>(_onLoadSalesOrders);
    on<CreateSalesOrderEvent>(_onCreateSalesOrder);
    on<UpdateSalesOrderStatusEvent>(_onUpdateSalesOrder);
    on<DeleteSalesOrderEvent>(_onDeleteSalesOrder);
  }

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
}
