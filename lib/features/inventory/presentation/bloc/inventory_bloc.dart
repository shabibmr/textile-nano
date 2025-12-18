import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/uom.dart';
import '../../domain/usecases/product_usecases.dart';
import '../../domain/usecases/uom_usecases.dart';

part 'inventory_event.dart';
part 'inventory_state.dart';

@injectable
class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final GetProducts getProducts;
  final GetUoms getUoms;
  final CreateProduct createProduct;
  final UpdateProduct updateProduct;
  final DeleteProduct deleteProduct;
  final CreateUom createUom;
  final UpdateUom updateUom;
  final DeleteUom deleteUom;

  InventoryBloc({
    required this.getProducts,
    required this.getUoms,
    required this.createProduct,
    required this.updateProduct,
    required this.deleteProduct,
    required this.createUom,
    required this.updateUom,
    required this.deleteUom,
  }) : super(InventoryInitial()) {
    on<LoadInventoryEvent>(_onLoadInventory);
    on<AddProductEvent>(_onAddProduct);
    on<UpdateProductEvent>(_onUpdateProduct);
    on<DeleteProductEvent>(_onDeleteProduct);
    on<AddUomEvent>(_onAddUom);
    on<UpdateUomEvent>(_onUpdateUom);
    on<DeleteUomEvent>(_onDeleteUom);
  }

  Future<void> _onLoadInventory(
    LoadInventoryEvent event,
    Emitter<InventoryState> emit,
  ) async {
    emit(InventoryLoading());

    final productsResult = await getProducts();
    final uomsResult = await getUoms();

    productsResult.fold((failure) => emit(InventoryError(failure.message)), (
      products,
    ) {
      uomsResult.fold(
        (failure) => emit(InventoryError(failure.message)),
        (uoms) => emit(InventoryLoaded(products: products, uoms: uoms)),
      );
    });
  }

  Future<void> _onAddProduct(
    AddProductEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await createProduct(event.product);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(LoadInventoryEvent()),
    );
  }

  Future<void> _onUpdateProduct(
    UpdateProductEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await updateProduct(event.product);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(LoadInventoryEvent()),
    );
  }

  Future<void> _onDeleteProduct(
    DeleteProductEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await deleteProduct(event.id);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(LoadInventoryEvent()),
    );
  }

  Future<void> _onAddUom(
    AddUomEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await createUom(event.uom);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(LoadInventoryEvent()),
    );
  }

  Future<void> _onUpdateUom(
    UpdateUomEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await updateUom(event.uom);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(LoadInventoryEvent()),
    );
  }

  Future<void> _onDeleteUom(
    DeleteUomEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await deleteUom(event.id);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(LoadInventoryEvent()),
    );
  }
}
