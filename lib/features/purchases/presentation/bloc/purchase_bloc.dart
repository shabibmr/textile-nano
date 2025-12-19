import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/purchase_usecases.dart';
import 'purchase_event.dart';
import 'purchase_state.dart';

@injectable
class PurchaseBloc extends Bloc<PurchaseEvent, PurchaseState> {
  final GetPurchaseOrders getPurchaseOrders;
  final CreatePurchaseOrder createPurchaseOrder;
  final UpdatePurchaseOrder updatePurchaseOrder;
  final DeletePurchaseOrder deletePurchaseOrder;

  PurchaseBloc({
    required this.getPurchaseOrders,
    required this.createPurchaseOrder,
    required this.updatePurchaseOrder,
    required this.deletePurchaseOrder,
  }) : super(PurchaseInitial()) {
    on<LoadPurchaseOrdersEvent>(_onLoadPurchaseOrders);
    on<CreatePurchaseOrderEvent>(_onCreatePurchaseOrder);
    on<UpdatePurchaseOrderEvent>(_onUpdatePurchaseOrder);
    on<DeletePurchaseOrderEvent>(_onDeletePurchaseOrder);
  }

  Future<void> _onLoadPurchaseOrders(
    LoadPurchaseOrdersEvent event,
    Emitter<PurchaseState> emit,
  ) async {
    emit(PurchaseLoading());
    final result = await getPurchaseOrders();
    result.fold(
      (failure) => emit(PurchaseError(failure.message)),
      (orders) => emit(PurchaseLoaded(orders)),
    );
  }

  Future<void> _onCreatePurchaseOrder(
    CreatePurchaseOrderEvent event,
    Emitter<PurchaseState> emit,
  ) async {
    emit(PurchaseLoading());
    final result = await createPurchaseOrder(event.order);
    result.fold((failure) => emit(PurchaseError(failure.message)), (_) {
      emit(const PurchaseSuccess('Purchase Order created successfully'));
      add(const LoadPurchaseOrdersEvent());
    });
  }

  Future<void> _onUpdatePurchaseOrder(
    UpdatePurchaseOrderEvent event,
    Emitter<PurchaseState> emit,
  ) async {
    emit(PurchaseLoading());
    final result = await updatePurchaseOrder(event.order);
    result.fold((failure) => emit(PurchaseError(failure.message)), (_) {
      emit(const PurchaseSuccess('Purchase Order updated successfully'));
      add(const LoadPurchaseOrdersEvent());
    });
  }

  Future<void> _onDeletePurchaseOrder(
    DeletePurchaseOrderEvent event,
    Emitter<PurchaseState> emit,
  ) async {
    emit(PurchaseLoading());
    final result = await deletePurchaseOrder(event.id);
    result.fold((failure) => emit(PurchaseError(failure.message)), (_) {
      emit(const PurchaseSuccess('Purchase Order deleted successfully'));
      add(const LoadPurchaseOrdersEvent());
    });
  }
}
