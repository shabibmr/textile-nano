import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/popup_editor.dart';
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
import 'add_edit_product_page.dart';
import 'uom_editor_dialog.dart';
import 'uom_view_dialog.dart';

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
        )..add(const LoadInventoryEvent());
      },
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            // Tab bar for Products and UOM
            Container(
              color: Theme.of(context).colorScheme.surface,
              child: TabBar(
                tabs: const [
                  Tab(text: 'Products', icon: Icon(Icons.inventory_2)),
                  Tab(text: 'Units (UOM)', icon: Icon(Icons.square_foot)),
                ],
              ),
            ),
            // Tab views
            Expanded(
              child: TabBarView(
                children: const [ProductListView(), UomListView()],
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
      ),
    );
  }

  void _onAdd(BuildContext context) {
    final tabIndex = DefaultTabController.of(context).index;
    if (tabIndex == 0) {
      // Add product
      final state = context.read<InventoryBloc>().state;
      if (state is InventoryLoaded) {
        PopupEditor.show(
          context: context,
          title: 'Add Product',
          child: BlocProvider.value(
            value: context.read<InventoryBloc>(),
            child: AddEditProductPage(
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
    } else {
      // Add UOM
      PopupEditor.show(
        context: context,
        title: 'Add UOM',
        child: BlocProvider.value(
          value: context.read<InventoryBloc>(),
          child: const UomEditorDialog(),
        ),
      );
    }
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
                  PopupEditor.show(
                    context: context,
                    title: 'Edit Product',
                    child: BlocProvider.value(
                      value: context.read<InventoryBloc>(),
                      child: AddEditProductPage(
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
              context.read<InventoryBloc>().add(DeleteProductEvent(product.id.toString()));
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
      title:
          'UOM Details', // This might be overridden by the ViewDialog's title logic if it was a page, but here we pass child
      // Actually UomViewDialog uses PopupEditor internally?
      // Wait, UomViewDialog returns a PopupEditor widget.
      // PopupEditor.show wraps the child in a Dialog/Route.
      // IF UomViewDialog ALREADY returns a PopupEditor, we shouldn't wrap it in another PopupEditor usually?
      // Check UomViewDialog implementation...
      // It returns PopupEditor(...) text.
      // PopupEditor is a Widget (Scaffold).
      // PopupEditor.show wraps a child in a Dialog(child: child).
      // If Child is PopupEditor, then we have Dialog(child: PopupEditor). That works.
      // BUT PopupEditor.show ALSO sets title and actions if passed...
      // Wait, let's look at PopupEditor.show signature.
      // It takes `child`.
      // The `UomViewDialog` I wrote invokes `PopupEditor` in its build.
      // So if I do PopupEditor.show(child: UomViewDialog), I might get double headers if I am not careful?
      // PopupEditor.show() creates a layout.
      // Actually, typically `PopupEditor.show` takes the *content* Widget, not a Widget that is already a `PopupEditor`.
      // `UomEditorDialog` returns `PopupEditor`.
      // `AddEditProductPage` returns `PopupEditor`.
      // `InventoryPage` calls `PopupEditor.show(child: AddEditProductPage)`.
      // So `AddEditProductPage` probably SHOULD NOT return `PopupEditor` if `PopupEditor.show` also adds UI?
      // Let's re-read `popup_editor.dart`.
      // `PopupEditor.show` => uses logic to pick `showDialog` or `Navigator.push`.
      // If mobile: `MaterialPageRoute(builder: (context) => PopupEditor(...))` // It wraps child in PopupEditor!
      // If desktop: `showDialog(builder: (context) => Dialog(child: PopupEditor(...)))`.
      // NO. `PopupEditor.show` creates a `PopupEditor` widget instance.
      // `PopupEditor.show` implementation:
      // `builder: (context) => PopupEditor(title: title, child: child, ...)`
      // So the `child` passed to `PopupEditor.show` should be the *content* of the form, NOT a `PopupEditor` widget itself.
      //
      // BUT `UomEditorDialog` and `UomViewDialog` I just wrote RETURN `PopupEditor` from their `build` method.
      // If I pass `UomEditorDialog` as `child` to `PopupEditor.show`, I will have `PopupEditor(child: PopupEditor(...))`. Nested headers!
      //
      // CORRECTION NEEDED:
      // 1. `UomEditorDialog` should just return the Form content. `PopupEditor.show` handles the scaffold/shell.
      // OR
      // 2. `InventoryPage` shouldn't use `PopupEditor.show` if the child is already a full page/dialog wrapper.
      //
      // Existing `AddEditProductPage` (I didn't check its content fully, but usually "Pages" are full widgets).
      // Let's check `AddEditProductPage` if I can? Not right now.
      // Let's check `popup_editor.dart` again.
      // `PopupEditor` is a `StatelessWidget`.
      // `PopupEditor.show` returns `Future`.
      // It builds `PopupEditor(...)`.
      //
      // IF `UomEditorDialog` returns `PopupEditor`, then `PopupEditor.show` wrapping it is BAD.
      //
      // OPTION A: `UomEditorDialog` returns just the content. `PopupEditor.show` is called with title etc.
      // OPTION B: `UomEditorDialog` manages its own `show` method or we just using `showDialog`.
      //
      // In `InventoryPage`, `_onAdd` calls `PopupEditor.show(..., child: AddEditProductPage...)`.
      // This implies `AddEditProductPage` is likely just the content form.
      //
      // BUT, in my `UomEditorDialog` and `UomViewDialog`, I explicitly used `PopupEditor` in `build`.
      // I should FIX `UomEditorDialog` and `UomViewDialog` to NOT return `PopupEditor` if I plan to use `PopupEditor.show`.
      // OR, I verify if `InventoryPage` calling `PopupEditor.show` is the pattern I should follow.
      //
      // Let's look at `AddEditUomDialog` (the old one) that I am replacing.
      // It returned `AlertDialog`. And `InventoryPage` called `showDialog(child: AddEditUomDialog)`.
      // It DID NOT use `PopupEditor.show`.
      //
      // `InventoryPage` uses `PopupEditor.show` for PRODUCTS: `PopupEditor.show(..., child: AddEditProductPage)`.
      //
      // So if I want to use `PopupEditor.show` pattern for UOMs too:
      // My `UomEditorDialog` should just be the form fields. Not the `PopupEditor` widget.
      // My `UomViewDialog` should just be the details column.
      //
      // I WILL REWRITE `UomEditorDialog` and `UomViewDialog` to just be the content widgets.
      // AND I will use `PopupEditor.show` in `InventoryPage` (and inside the dialogs for navigation if needed).
      //
      // Wait, `UomViewDialog` actions (Edit/Delete) need to be somewhere.
      // If `PopupEditor.show` allows passing `actions` arg? Yes.
      // So `UomViewDialog` widget can build the content.
      // The `actions` (Edit/Delete) can be passed to `PopupEditor.show`'s `actions` parameter?
      // `actions` in `PopupEditor` are for AppBar actions usually? No, `_buildActionBar`.
      // `PopupEditor` has `onSave`, `onCancel`.
      // For View, we might want custom buttons. `PopupEditor` supports `actions` (AppBar) or `_buildActionBar` (bottom).
      // `_buildActionBar` only shows if `onSave` or `onCancel` is set.
      //
      // If I want "Edit" and "Delete" buttons at bottom right:
      // I can pass them as part of the `child` content of `UomViewDialog`.
      // And `PopupEditor.show` provides the title and close button (AppBar).
      //
      // So:
      // 1. Rewrite `UomEditorDialog` to strictly be the Form (Column). Remove `PopupEditor` wrapper.
      // 2. Rewrite `UomViewDialog` to strictly be the View (Column). Remove `PopupEditor` wrapper.
      // 3. In `InventoryPage`, call `PopupEditor.show(child: UomViewDialog(...))`.
      //
      // NOTE: `UomViewDialog` handles its own "Edit" button click. It needs `context` to close/open new dialog.
      //
      // Let's fix the files I just wrote first? Or just fix them in the next step?
      // I will fix `InventoryPage` now assuming `UomViewDialog` is just content.
      // I need to update `UomViewDialog` and `UomEditorDialog` too.
      //
      // I'll do `InventoryPage` assuming `UomViewDialog` is just the widget.
      // And then I'll use `multi_replace` or `write_to_file` to fix the dialogs.
      //
      child: BlocProvider.value(
        value: context.read<InventoryBloc>(),
        child: UomViewDialog(uom: uom),
      ),
    );
  }
}
