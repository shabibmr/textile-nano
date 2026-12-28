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
  State<AddEditProductPage> createState() => AddEditProductPageState();
}

class AddEditProductPageState extends State<AddEditProductPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _skuController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _salesPriceController;
  late TextEditingController _reorderController;
  late TextEditingController _openingDateController;
  late TextEditingController _openingQtyController;
  late TextEditingController _openingValueController;
  late TextEditingController _localNameController;
  late TextEditingController _barcodeController;
  late TextEditingController _hsnController;
  late TextEditingController _shelfLifeController;
  late TextEditingController _warrantyController;
  late TextEditingController _weightController;
  late TextEditingController _photoController;

  bool _isSalesItem = true;
  bool _isPurchaseItem = true;
  bool _showMore = false;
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
    _reorderController = TextEditingController(
      text: widget.product?.reorderLevel?.toString() ?? '',
    );
    _openingDateController = TextEditingController(
      text: widget.product?.openingBalanceDate ?? '',
    );
    _openingQtyController = TextEditingController(
      text: widget.product?.openingBalanceQuantity?.toString() ?? '',
    );
    _openingValueController = TextEditingController(
      text: widget.product?.openingBalanceValue?.toString() ?? '',
    );
    _localNameController = TextEditingController(
      text: widget.product?.nameLocal ?? '',
    );
    _barcodeController = TextEditingController(
      text: widget.product?.barcode ?? '',
    );
    _hsnController = TextEditingController(text: widget.product?.hsnCode ?? '');
    _shelfLifeController = TextEditingController(
      text: widget.product?.shelfLifeDays?.toString() ?? '',
    );
    _warrantyController = TextEditingController(
      text: widget.product?.warrantyDays?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.product?.weight?.toString() ?? '',
    );
    _photoController = TextEditingController(
      text: widget.product?.displayImageUrl ?? '',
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
  void dispose() {
    for (final controller in [
      _nameController,
      _descController,
      _skuController,
      _purchasePriceController,
      _salesPriceController,
      _reorderController,
      _openingDateController,
      _openingQtyController,
      _openingValueController,
      _localNameController,
      _barcodeController,
      _hsnController,
      _shelfLifeController,
      _warrantyController,
      _weightController,
      _photoController,
    ]) {
      controller.dispose();
    }
    super.dispose();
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
                    label: 'VAT',
                    value: _selectedTax,
                    items: widget.taxes,
                    itemLabel: (item) => item.taxName ?? '',
                    onChanged: (v) => setState(() => _selectedTax = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reorderController,
              decoration: const InputDecoration(
                labelText: 'Reorder level',
                border: OutlineInputBorder(),
                helperText: 'Warn on the dashboard when stock falls to this',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Opening stock'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _openingDateController,
              decoration: const InputDecoration(
                labelText: 'Opening date',
                border: OutlineInputBorder(),
                hintText: 'YYYY-MM-DD',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _openingQtyController,
                    decoration: const InputDecoration(
                      labelText: 'Opening quantity',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _openingValueController,
                    decoration: const InputDecoration(
                      labelText: 'Opening value',
                      border: OutlineInputBorder(),
                      prefixText: 'AED ',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _showMore = !_showMore),
                child: Text(_showMore ? 'Hide extra details' : 'More details'),
              ),
            ),
            if (_showMore) ...[
              TextFormField(
                controller: _localNameController,
                decoration: const InputDecoration(
                  labelText: 'Local name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _barcodeController,
                decoration: const InputDecoration(
                  labelText: 'Barcode',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hsnController,
                decoration: const InputDecoration(
                  labelText: 'HSN',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _shelfLifeController,
                      decoration: const InputDecoration(
                        labelText: 'Shelf life (days)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _warrantyController,
                      decoration: const InputDecoration(
                        labelText: 'Warranty (days)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(
                  labelText: 'Weight',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _photoController,
                decoration: const InputDecoration(
                  labelText: 'Photo link',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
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
                      prefixText: 'AED ',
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
                      prefixText: 'AED ',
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
          ],
        ),
      ),
    );
  }

  void save() {
    _save();
  }

  String? _blank(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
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
      initialValue: value,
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
        description: _blank(_descController.text),
        skuCode: _blank(_skuController.text),
        nameLocal: _blank(_localNameController.text),
        barcode: _blank(_barcodeController.text),
        hsnCode: _blank(_hsnController.text),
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
        reorderLevel: double.tryParse(_reorderController.text),
        openingBalanceDate: _blank(_openingDateController.text),
        openingBalanceQuantity: double.tryParse(_openingQtyController.text),
        openingBalanceValue: double.tryParse(_openingValueController.text),
        shelfLifeDays: int.tryParse(_shelfLifeController.text),
        warrantyDays: int.tryParse(_warrantyController.text),
        weight: double.tryParse(_weightController.text),
        displayImageUrl: _blank(_photoController.text),
        quantityOnHand: widget.product?.quantityOnHand ?? 0,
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
