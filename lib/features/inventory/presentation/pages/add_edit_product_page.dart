import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/uom.dart';
import '../../domain/entities/brand.dart';
import '../../domain/entities/item_category.dart';
import '../../domain/entities/inventory_group.dart';
import '../../domain/entities/tax_master.dart';
import '../../domain/entities/godown.dart';
import '../bloc/inventory_bloc.dart';

class AddEditProductPage extends StatefulWidget {
  final Item? product;
  final List<Uom> uoms;
  final List<Brand> brands;
  final List<ItemCategory> categories;
  final List<InventoryGroup> groups;
  final List<TaxMaster> taxes;
  final List<Godown> godowns;

  const AddEditProductPage({
    super.key,
    this.product,
    required this.uoms,
    required this.brands,
    required this.categories,
    required this.groups,
    required this.taxes,
    required this.godowns,
  });

  @override
  State<AddEditProductPage> createState() => _AddEditProductPageState();
}

class _AddEditProductPageState extends State<AddEditProductPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _skuController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _salesPriceController;

  bool _isSalesItem = true;
  bool _isPurchaseItem = true;
  Uom? _selectedUom;
  Brand? _selectedBrand;
  ItemCategory? _selectedCategory;
  InventoryGroup? _selectedGroup;
  TaxMaster? _selectedTax;
  Godown? _selectedGodown;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name);
    _descController = TextEditingController(text: widget.product?.description);
    _skuController = TextEditingController(text: widget.product?.skuCode);
    _purchasePriceController = TextEditingController(
      text: widget.product?.standardCost?.toString() ?? '',
    );
    _salesPriceController = TextEditingController(
      text: widget.product?.defaultPrice?.toString() ?? '',
    );

    if (widget.product != null) {
      _isSalesItem = widget.product!.isSalesItem;
      _isPurchaseItem = widget.product!.isPurchaseItem;
      _selectedUom = widget.product!.defaultUom;
      _selectedBrand = widget.product!.brand;
      _selectedCategory = widget.product!.category;
      _selectedGroup = widget.product!.group;
      _selectedTax = widget.product!.tax;
      _selectedGodown = widget.product!.godown;
    } else {
      if (widget.uoms.isNotEmpty) _selectedUom = widget.uoms.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('General Information'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Product Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _skuController,
              decoration: const InputDecoration(
                labelText: 'SKU / Item Code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Classification'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDropdown<ItemCategory>(
                    label: 'Category',
                    value: _selectedCategory,
                    items: widget.categories,
                    itemLabel: (item) => item.name ?? '',
                    onChanged: (v) => setState(() => _selectedCategory = v),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDropdown<InventoryGroup>(
                    label: 'Group',
                    value: _selectedGroup,
                    items: widget.groups,
                    itemLabel: (item) => item.name ?? '',
                    onChanged: (v) => setState(() => _selectedGroup = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDropdown<Brand>(
                    label: 'Brand',
                    value: _selectedBrand,
                    items: widget.brands,
                    itemLabel: (item) => item.name ?? '',
                    onChanged: (v) => setState(() => _selectedBrand = v),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDropdown<Uom>(
                    label: 'UOM',
                    value: _selectedUom,
                    items: widget.uoms,
                    itemLabel: (item) => '${item.name} (${item.symbol})',
                    onChanged: (v) => setState(() => _selectedUom = v),
                    validator: (v) => v == null ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Inventory & Tax'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDropdown<Godown>(
                    label: 'Default Godown',
                    value: _selectedGodown,
                    items: widget.godowns,
                    itemLabel: (item) => item.godownName ?? '',
                    onChanged: (v) => setState(() => _selectedGodown = v),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDropdown<TaxMaster>(
                    label: 'Tax / GST',
                    value: _selectedTax,
                    items: widget.taxes,
                    itemLabel: (item) => item.taxName ?? '',
                    onChanged: (v) => setState(() => _selectedTax = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Pricing & Status'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _purchasePriceController,
                    decoration: const InputDecoration(
                      labelText: 'Standard Cost',
                      border: OutlineInputBorder(),
                      prefixText: '\$',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _salesPriceController,
                    decoration: const InputDecoration(
                      labelText: 'Default Price',
                      border: OutlineInputBorder(),
                      prefixText: '\$',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Sales Item'),
              value: _isSalesItem,
              onChanged: (v) => setState(() => _isSalesItem = v),
            ),
            SwitchListTile(
              title: const Text('Purchase Item'),
              value: _isPurchaseItem,
              onChanged: (v) => setState(() => _isPurchaseItem = v),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save Product'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required void Function(T?) onChanged,
    String? Function(T?)? validator,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: items
          .map((i) => DropdownMenuItem(value: i, child: Text(itemLabel(i))))
          .toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final product = Item(
        id: widget.product?.id,
        name: _nameController.text,
        description: _descController.text,
        skuCode: _skuController.text,
        isSalesItem: _isSalesItem,
        isPurchaseItem: _isPurchaseItem,
        defaultUom: _selectedUom!,
        brand: _selectedBrand,
        category: _selectedCategory,
        group: _selectedGroup,
        tax: _selectedTax,
        godown: _selectedGodown,
        standardCost: double.tryParse(_purchasePriceController.text),
        defaultPrice: double.tryParse(_salesPriceController.text),
      );

      if (widget.product == null) {
        context.read<InventoryBloc>().add(AddProductEvent(product));
      } else {
        context.read<InventoryBloc>().add(UpdateProductEvent(product));
      }
      Navigator.pop(context);
    }
  }
}
