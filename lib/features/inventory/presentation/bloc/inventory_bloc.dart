import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/uom.dart';
import '../../domain/entities/brand.dart';
import '../../domain/entities/item_category.dart';
import '../../domain/entities/inventory_group.dart';
import '../../domain/entities/tax_master.dart';
import '../../domain/entities/godown.dart';
import '../../domain/usecases/brand_usecases.dart';
import '../../domain/usecases/category_usecases.dart';
import '../../domain/usecases/group_usecases.dart';
import '../../domain/usecases/tax_usecases.dart';
import '../../domain/usecases/godown_usecases.dart';
import '../../domain/usecases/item_usecases.dart';
import '../../domain/usecases/uom_usecases.dart';

part 'inventory_event.dart';
part 'inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final GetItems getItems;
  final GetUoms getUoms;
  final GetBrands getBrands;
  final GetItemCategories getItemCategories;
  final GetInventoryGroups getInventoryGroups;
  final GetTaxMasters getTaxMasters;
  final GetGodowns getGodowns;
  final CreateItem createItem;
  final UpdateItem updateItem;
  final DeleteItem deleteItem;
  final CreateUom createUom;
  final UpdateUom updateUom;
  final DeleteUom deleteUom;
  final CreateInventoryGroup createInventoryGroup;
  final UpdateInventoryGroup updateInventoryGroup;
  final DeleteInventoryGroup deleteInventoryGroup;
  final CreateGodown createGodown;
  final UpdateGodown updateGodown;
  final DeleteGodown deleteGodown;
  final CreateTaxMaster createTaxMaster;
  final UpdateTaxMaster updateTaxMaster;
  final DeleteTaxMaster deleteTaxMaster;

  InventoryBloc({
    required this.getItems,
    required this.getUoms,
    required this.getBrands,
    required this.getItemCategories,
    required this.getInventoryGroups,
    required this.getTaxMasters,
    required this.getGodowns,
    required this.createItem,
    required this.updateItem,
    required this.deleteItem,
    required this.createUom,
    required this.updateUom,
    required this.deleteUom,
    required this.createInventoryGroup,
    required this.updateInventoryGroup,
    required this.deleteInventoryGroup,
    required this.createGodown,
    required this.updateGodown,
    required this.deleteGodown,
    required this.createTaxMaster,
    required this.updateTaxMaster,
    required this.deleteTaxMaster,
  }) : super(InventoryInitial()) {
    on<LoadInventoryEvent>(_onLoadInventory);
    on<AddProductEvent>(_onAddProduct);
    on<UpdateProductEvent>(_onUpdateProduct);
    on<DeleteProductEvent>(_onDeleteProduct);
    on<AddUomEvent>(_onAddUom);
    on<UpdateUomEvent>(_onUpdateUom);
    on<DeleteUomEvent>(_onDeleteUom);
    on<AddInventoryGroupEvent>(_onAddInventoryGroup);
    on<UpdateInventoryGroupEvent>(_onUpdateInventoryGroup);
    on<DeleteInventoryGroupEvent>(_onDeleteInventoryGroup);
    on<AddGodownEvent>(_onAddGodown);
    on<UpdateGodownEvent>(_onUpdateGodown);
    on<DeleteGodownEvent>(_onDeleteGodown);
    on<AddTaxEvent>(_onAddTax);
    on<UpdateTaxEvent>(_onUpdateTax);
    on<DeleteTaxEvent>(_onDeleteTax);
  }

  Future<void> _onLoadInventory(
    LoadInventoryEvent event,
    Emitter<InventoryState> emit,
  ) async {
    emit(InventoryLoading());

    final results = await Future.wait([
      getItems(),
      getUoms(),
      getBrands(),
      getItemCategories(),
      getInventoryGroups(),
      getTaxMasters(),
      getGodowns(),
    ]);

    final productsRes = results[0] as Either<Failure, List<Item>>;
    final uomsRes = results[1] as Either<Failure, List<Uom>>;
    final brandsRes = results[2] as Either<Failure, List<Brand>>;
    final categoriesRes = results[3] as Either<Failure, List<ItemCategory>>;
    final groupsRes = results[4] as Either<Failure, List<InventoryGroup>>;
    final taxesRes = results[5] as Either<Failure, List<TaxMaster>>;
    final godownsRes = results[6] as Either<Failure, List<Godown>>;

    // Check for failures
    String? errorMessage;
    productsRes.leftMap((f) => errorMessage = f.message);
    uomsRes.leftMap((f) => errorMessage = f.message);
    brandsRes.leftMap((f) => errorMessage = f.message);
    categoriesRes.leftMap((f) => errorMessage = f.message);
    groupsRes.leftMap((f) => errorMessage = f.message);
    taxesRes.leftMap((f) => errorMessage = f.message);
    godownsRes.leftMap((f) => errorMessage = f.message);

    if (errorMessage != null) {
      emit(InventoryError(errorMessage!));
      return;
    }

    emit(InventoryLoaded(
      products: productsRes.getOrElse(() => []),
      uoms: uomsRes.getOrElse(() => []),
      brands: brandsRes.getOrElse(() => []),
      categories: categoriesRes.getOrElse(() => []),
      groups: groupsRes.getOrElse(() => []),
      taxes: taxesRes.getOrElse(() => []),
      godowns: godownsRes.getOrElse(() => []),
    ));
  }

  Future<void> _onAddProduct(
    AddProductEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await createItem(event.product);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onUpdateProduct(
    UpdateProductEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await updateItem(event.product);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onDeleteProduct(
    DeleteProductEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await deleteItem(event.id);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onAddUom(
    AddUomEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await createUom(event.uom);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onUpdateUom(
    UpdateUomEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await updateUom(event.uom);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onDeleteUom(
    DeleteUomEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await deleteUom(event.id);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onAddInventoryGroup(
    AddInventoryGroupEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await createInventoryGroup(event.group);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onUpdateInventoryGroup(
    UpdateInventoryGroupEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await updateInventoryGroup(event.group);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onDeleteInventoryGroup(
    DeleteInventoryGroupEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await deleteInventoryGroup(event.id);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onAddGodown(
    AddGodownEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await createGodown(event.godown);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onUpdateGodown(
    UpdateGodownEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await updateGodown(event.godown);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onDeleteGodown(
    DeleteGodownEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await deleteGodown(event.id);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onAddTax(
    AddTaxEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await createTaxMaster(event.tax);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onUpdateTax(
    UpdateTaxEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await updateTaxMaster(event.tax);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }

  Future<void> _onDeleteTax(
    DeleteTaxEvent event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await deleteTaxMaster(event.id);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) => add(const LoadInventoryEvent()),
    );
  }
}
