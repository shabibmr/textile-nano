import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../../../core/widgets/shell_links.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/uom.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/brand_usecases.dart';
import '../../domain/usecases/category_usecases.dart';
import '../../domain/usecases/group_usecases.dart';
import '../../domain/usecases/tax_usecases.dart';
import '../../domain/usecases/godown_usecases.dart';
import '../../domain/usecases/item_usecases.dart';
import '../../domain/usecases/uom_usecases.dart';
import '../bloc/inventory_bloc.dart';
import '../widgets/product_list_item.dart';
import '../widgets/product_grid_item.dart';
import 'add_edit_product_page.dart';
import 'uom_editor_dialog.dart';
import 'uom_view_dialog.dart';
import '../../domain/entities/inventory_group.dart';
import 'inventory_group_editor.dart';
import 'godown_editor.dart';
import 'tax_editor.dart';

/// Inventory tab content for the home shell
/// Displays products and UOMs in tabs
class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final repo = context.read<InventoryRepository>();
        return InventoryBloc(
          getItems: GetItems(repo),
          getUoms: GetUoms(repo),
          getBrands: GetBrands(repo),
          getItemCategories: GetItemCategories(repo),
          getInventoryGroups: GetInventoryGroups(repo),
          getTaxMasters: GetTaxMasters(repo),
          getGodowns: GetGodowns(repo),
          createItem: CreateItem(repo),
          updateItem: UpdateItem(repo),
          deleteItem: DeleteItem(repo),
          createUom: CreateUom(repo),
          updateUom: UpdateUom(repo),
          deleteUom: DeleteUom(repo),
          createInventoryGroup: CreateInventoryGroup(repo),
          updateInventoryGroup: UpdateInventoryGroup(repo),
          deleteInventoryGroup: DeleteInventoryGroup(repo),
          createGodown: CreateGodown(repo),
          updateGodown: UpdateGodown(repo),
          deleteGodown: DeleteGodown(repo),
          createTaxMaster: CreateTaxMaster(repo),
          updateTaxMaster: UpdateTaxMaster(repo),
          deleteTaxMaster: DeleteTaxMaster(repo),
        )..add(const LoadInventoryEvent());
      },
      child: DefaultTabController(
        length: 5,
        child: Builder(
          builder: (context) {
            return ShellActionRegistration(
              attach: (links, action) => links.addProduct = action,
              action: () {
                DefaultTabController.of(context).animateTo(0);
                _onAdd(context);
              },
              child: Column(
                children: [
                  // Tab bar for Products and UOM
                  Container(
                    color: Theme.of(context).colorScheme.surface,
                    child: TabBar(
                      isScrollable: true,
                      tabs: const [
                        Tab(text: 'Products', icon: Icon(Icons.inventory_2)),
                        Tab(text: 'Groups', icon: Icon(Icons.category)),
                        Tab(text: 'Units (UOM)', icon: Icon(Icons.square_foot)),
                        Tab(text: 'Godowns', icon: Icon(Icons.warehouse_outlined)),
                        Tab(text: 'Taxes', icon: Icon(Icons.percent)),
                      ],
                    ),
                  ),
                  // Tab views
                  Expanded(
                    child: TabBarView(
                      children: const [
                        ProductListView(),
                        InventoryGroupListView(),
                        UomListView(),
                        GodownListView(),
                        TaxListView(),
                      ],
                    ),
                  ),
                  // Floating action button for adding items
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: Builder(
                        builder: (context) => FloatingActionButton.extended(
                          onPressed: () => _onAdd(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Add New'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _onAdd(BuildContext context) {
    final tabIndex = DefaultTabController.of(context).index;
    if (tabIndex == 0) {
      // Add product
      final state = context.read<InventoryBloc>().state;
      if (state is InventoryLoaded) {
        final productKey = GlobalKey<AddEditProductPageState>();
        PopupEditor.show(
          context: context,
          title: 'Add Product',
          onSave: () => productKey.currentState?.save(),
          child: BlocProvider.value(
            value: context.read<InventoryBloc>(),
            child: AddEditProductPage(
              key: productKey,
              uoms: state.uoms,
              brands: state.brands,
              categories: state.categories,
              groups: state.groups,
              taxes: state.taxes,
              godowns: state.godowns,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please wait for inventory to load')),
        );
      }
    } else if (tabIndex == 1) {
      // Add Inventory Group
      final state = context.read<InventoryBloc>().state;
      if (state is InventoryLoaded) {
        final groupKey = GlobalKey<InventoryGroupEditorState>();
        PopupEditor.show(
          context: context,
          title: 'Add Group',
          onSave: () => groupKey.currentState?.save(),
          child: BlocProvider.value(
            value: context.read<InventoryBloc>(),
            child: InventoryGroupEditor(key: groupKey, allGroups: state.groups),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please wait for inventory to load')),
        );
      }
    } else if (tabIndex == 2) {
      final uomKey = GlobalKey<UomEditorDialogState>();
      PopupEditor.show(
        context: context,
        title: 'Add UOM',
        onSave: () => uomKey.currentState?.save(),
        child: BlocProvider.value(
          value: context.read<InventoryBloc>(),
          child: UomEditorDialog(key: uomKey),
        ),
      );
    } else if (tabIndex == 3) {
      final godownKey = GlobalKey<GodownEditorState>();
      PopupEditor.show(
        context: context,
        title: 'Add Godown',
        onSave: () => godownKey.currentState?.save(),
        child: BlocProvider.value(
          value: context.read<InventoryBloc>(),
          child: GodownEditor(key: godownKey),
        ),
      );
    } else {
      final taxKey = GlobalKey<TaxEditorState>();
      PopupEditor.show(
        context: context,
        title: 'Add Tax',
        onSave: () => taxKey.currentState?.save(),
        child: BlocProvider.value(
          value: context.read<InventoryBloc>(),
          child: TaxEditor(key: taxKey),
        ),
      );
    }
  }
}

class ProductListView extends StatefulWidget {
  const ProductListView({super.key});

  @override
  State<ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<ProductListView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedBrand;
  bool _isGridView = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
                Text(state.message, style: const TextStyle(color: Colors.red)),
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
          final filteredProducts = state.products.where((product) {
            final matchesSearch =
                product.name.toLowerCase().contains(_searchQuery) ||
                (product.skuCode?.toLowerCase().contains(_searchQuery) ??
                    false);
            final matchesCategory =
                _selectedCategory == null ||
                product.category?.id.toString() == _selectedCategory;
            final matchesBrand =
                _selectedBrand == null ||
                product.brand?.id.toString() == _selectedBrand;
            return matchesSearch && matchesCategory && matchesBrand;
          }).toList();

          return Column(
            children: [
              _buildFilterBar(context, state),
              Expanded(
                child: filteredProducts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty &&
                                      _selectedCategory == null &&
                                      _selectedBrand == null
                                  ? 'No products found. Add one!'
                                  : 'No products match your filters.',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : _isGridView
                    ? _buildGridView(filteredProducts, state)
                    : _buildListView(filteredProducts, state),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildFilterBar(BuildContext context, InventoryLoaded state) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withAlpha(51)),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                onPressed: () {
                  setState(() => _isGridView = !_isGridView);
                },
                icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
                tooltip: _isGridView ? 'Switch to List' : 'Switch to Grid',
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  label: 'Category',
                  selected: _selectedCategory != null,
                  onDeleted: _selectedCategory != null
                      ? () => setState(() => _selectedCategory = null)
                      : null,
                  onTap: () => _showFilterPicker(
                    'Category',
                    state.categories
                        .map((c) => MapEntry(c.id.toString(), c.name ?? ''))
                        .toList(),
                    _selectedCategory,
                    (val) => setState(() => _selectedCategory = val),
                  ),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Brand',
                  selected: _selectedBrand != null,
                  onDeleted: _selectedBrand != null
                      ? () => setState(() => _selectedBrand = null)
                      : null,
                  onTap: () => _showFilterPicker(
                    'Brand',
                    state.brands
                        .map((b) => MapEntry(b.id.toString(), b.name ?? ''))
                        .toList(),
                    _selectedBrand,
                    (val) => setState(() => _selectedBrand = val),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    VoidCallback? onDeleted,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      onDeleted: onDeleted,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  void _showFilterPicker(
    String title,
    List<MapEntry<String, String>> options,
    String? currentVal,
    Function(String?) onSelected,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    TextButton(
                      onPressed: () {
                        onSelected(null);
                        Navigator.pop(context);
                      },
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final item = options[index];
                    return ListTile(
                      title: Text(item.value),
                      trailing: currentVal == item.key
                          ? const Icon(Icons.check, color: Colors.blue)
                          : null,
                      onTap: () {
                        onSelected(item.key);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildListView(List<Product> products, InventoryLoaded state) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final product = products[index];
        final productKey = GlobalKey<AddEditProductPageState>();
        return ProductListItem(
          product: product,
          onEdit: () {
            PopupEditor.show(
              context: context,
              title: 'Edit Product',
              onSave: () => productKey.currentState?.save(),
              child: BlocProvider.value(
                value: context.read<InventoryBloc>(),
                child: AddEditProductPage(
                  key: productKey,
                  product: product,
                  uoms: state.uoms,
                  brands: state.brands,
                  categories: state.categories,
                  groups: state.groups,
                  taxes: state.taxes,
                  godowns: state.godowns,
                ),
              ),
            );
          },
          onDelete: () => _confirmDeleteProduct(context, product),
        );
      },
    );
  }

  Widget _buildGridView(List<Product> products, InventoryLoaded state) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: 0.75,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final productKey = GlobalKey<AddEditProductPageState>();
        return ProductGridItem(
          product: product,
          onEdit: () {
            PopupEditor.show(
              context: context,
              title: 'Edit Product',
              onSave: () => productKey.currentState?.save(),
              child: BlocProvider.value(
                value: context.read<InventoryBloc>(),
                child: AddEditProductPage(
                  key: productKey,
                  product: product,
                  uoms: state.uoms,
                  brands: state.brands,
                  categories: state.categories,
                  groups: state.groups,
                  taxes: state.taxes,
                  godowns: state.godowns,
                ),
              ),
            );
          },
          onDelete: () => _confirmDeleteProduct(context, product),
        );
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
              context.read<InventoryBloc>().add(
                DeleteProductEvent(product.id.toString()),
              );
              Navigator.pop(diagContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class UomListView extends StatefulWidget {
  const UomListView({super.key});

  @override
  State<UomListView> createState() => _UomListViewState();
}

class _UomListViewState extends State<UomListView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search UOMs...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<InventoryBloc, InventoryState>(
            builder: (context, state) {
              if (state is InventoryLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is InventoryLoaded) {
                final filteredUoms = state.uoms.where((uom) {
                  return uom.name.toLowerCase().contains(_searchQuery) ||
                      uom.symbol.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filteredUoms.isEmpty) {
                  return const Center(
                    child: Text('No Units of Measure found.'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredUoms.length,
                  itemBuilder: (context, index) {
                    final uom = filteredUoms[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            uom.symbol.isNotEmpty
                                ? uom.symbol.substring(0, 1).toUpperCase()
                                : '?',
                          ),
                        ),
                        title: Text(uom.name),
                        subtitle: Text('Symbol: ${uom.symbol}'),
                        onTap: () => _showUomView(context, uom),
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  void _showUomView(BuildContext context, Uom uom) {
    PopupEditor.show(
      context: context,
      title: 'UOM Details',
      child: BlocProvider.value(
        value: context.read<InventoryBloc>(),
        child: UomViewDialog(uom: uom),
      ),
    );
  }
}

class InventoryGroupListView extends StatefulWidget {
  const InventoryGroupListView({super.key});

  @override
  State<InventoryGroupListView> createState() => _InventoryGroupListViewState();
}

class _InventoryGroupListViewState extends State<InventoryGroupListView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search Groups...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<InventoryBloc, InventoryState>(
            builder: (context, state) {
              if (state is InventoryLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is InventoryLoaded) {
                final filteredGroups = state.groups.where((group) {
                  final name = group.name?.toLowerCase() ?? '';
                  if (_searchQuery.isEmpty) return true;
                  return name.contains(_searchQuery);
                }).toList();

                if (filteredGroups.isEmpty) {
                  return const Center(
                    child: Text('No Inventory Groups found.'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredGroups.length,
                  itemBuilder: (context, index) {
                    final group = filteredGroups[index];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.category),
                        ),
                        title: Text(group.name ?? 'Unnamed'),
                        subtitle: group.parent != null
                            ? Text('Parent: ${group.parent!.name}')
                            : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () =>
                                  _editGroup(context, group, state.groups),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _confirmDeleteGroup(context, group),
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
          ),
        ),
      ],
    );
  }

  void _editGroup(
    BuildContext context,
    InventoryGroup group,
    List<InventoryGroup> allGroups,
  ) {
    final groupKey = GlobalKey<InventoryGroupEditorState>();
    PopupEditor.show(
      context: context,
      title: 'Edit Group',
      onSave: () => groupKey.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<InventoryBloc>(),
        child: InventoryGroupEditor(
          key: groupKey,
          group: group,
          allGroups: allGroups,
        ),
      ),
    );
  }

  void _confirmDeleteGroup(BuildContext context, InventoryGroup group) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text('Delete Group'),
        content: Text('Are you sure you want to delete ${group.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<InventoryBloc>().add(
                DeleteInventoryGroupEvent(group.id.toString()),
              );
              Navigator.pop(diagContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
