import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/uom.dart';
import '../bloc/inventory_bloc.dart';
import '../widgets/product_list_item.dart';
import 'add_edit_product_page.dart';
import 'add_edit_uom_dialog.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<InventoryBloc>()..add(const LoadInventoryEvent()),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Inventory Master'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Products', icon: Icon(Icons.inventory_2)),
                Tab(text: 'Units (UOM)', icon: Icon(Icons.square_foot)),
              ],
            ),
          ),
          body: const TabBarView(children: [ProductListView(), UomListView()]),
          floatingActionButton: Builder(
            builder: (context) => FloatingActionButton.extended(
              onPressed: () => _onAdd(context),
              icon: const Icon(Icons.add),
              label: const Text('Add New'),
            ),
          ),
        ),
      ),
    );
  }

  void _onAdd(BuildContext context) {
    final tabIndex = DefaultTabController.of(context).index;
    if (tabIndex == 0) {
      final state = context.read<InventoryBloc>().state;
      if (state is InventoryLoaded) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<InventoryBloc>(),
              child: AddEditProductPage(uoms: state.uoms),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please wait for inventory to load')),
        );
      }
    } else {
      _showUomDialog(context);
    }
  }

  void _showUomDialog(BuildContext context, {Uom? uom}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<InventoryBloc>(),
        child: AddEditUomDialog(uom: uom),
      ),
    );
  }
}

class ProductListView extends StatelessWidget {
  const ProductListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryBloc, InventoryState>(
      builder: (context, state) {
        if (state is InventoryLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is InventoryError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(state.message),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<InventoryBloc>().add(
                    const LoadInventoryEvent(),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        } else if (state is InventoryLoaded) {
          if (state.products.isEmpty) {
            return const Center(child: Text('No products found. Add one!'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.products.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final product = state.products[index];
              return ProductListItem(
                product: product,
                onEdit: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<InventoryBloc>(),
                        child: AddEditProductPage(
                          product: product,
                          uoms: state.uoms,
                        ),
                      ),
                    ),
                  );
                },
                onDelete: () => _confirmDeleteProduct(context, product),
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _confirmDeleteProduct(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<InventoryBloc>().add(DeleteProductEvent(product.id));
              Navigator.pop(diagContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class UomListView extends StatelessWidget {
  const UomListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryBloc, InventoryState>(
      builder: (context, state) {
        if (state is InventoryLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is InventoryLoaded) {
          if (state.uoms.isEmpty) {
            return const Center(child: Text('No Units of Measure found.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.uoms.length,
            itemBuilder: (context, index) {
              final uom = state.uoms[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.square_foot)),
                  title: Text(uom.name),
                  subtitle: Text('Symbol: ${uom.symbol}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _showUomDialog(context, uom: uom),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => _confirmDeleteUom(context, uom),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _showUomDialog(BuildContext context, {Uom? uom}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<InventoryBloc>(),
        child: AddEditUomDialog(uom: uom),
      ),
    );
  }

  void _confirmDeleteUom(BuildContext context, Uom uom) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text('Delete UOM'),
        content: Text('Are you sure you want to delete ${uom.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<InventoryBloc>().add(DeleteUomEvent(uom.id));
              Navigator.pop(diagContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
