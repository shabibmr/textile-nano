import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/uom.dart';
import '../bloc/inventory_bloc.dart';

class AddEditProductPage extends StatefulWidget {
  final Product? product;
  final List<Uom> uoms;

  const AddEditProductPage({super.key, this.product, required this.uoms});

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
  late TextEditingController _stockController;

  ProductType _selectedType = ProductType.salesGood;
  Uom? _selectedUom;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name);
    _descController = TextEditingController(text: widget.product?.description);
    _skuController = TextEditingController(text: widget.product?.sku);
    _purchasePriceController = TextEditingController(
      text: widget.product?.purchasePrice.toString(),
    );
    _salesPriceController = TextEditingController(
      text: widget.product?.salesPrice.toString(),
    );
    _stockController = TextEditingController(
      text: widget.product?.currentStock.toString(),
    );

    if (widget.product != null) {
      _selectedType = widget.product!.type;
      _selectedUom = widget.uoms.firstWhere(
        (u) => u.id == widget.product!.uom.id,
      );
    } else if (widget.uoms.isNotEmpty) {
      _selectedUom = widget.uoms.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _skuController,
                      decoration: const InputDecoration(
                        labelText: 'SKU / Item Code',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<ProductType>(
                      value: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Type',
                        border: OutlineInputBorder(),
                      ),
                      items: ProductType.values
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.displayName),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Uom>(
                value: _selectedUom,
                decoration: const InputDecoration(
                  labelText: 'Unit of Measure',
                  border: OutlineInputBorder(),
                ),
                items: widget.uoms
                    .map(
                      (u) => DropdownMenuItem(
                        value: u,
                        child: Text('${u.name} (${u.symbol})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedUom = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _purchasePriceController,
                      decoration: const InputDecoration(
                        labelText: 'Purchase Price',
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
                        labelText: 'Sales Price',
                        border: OutlineInputBorder(),
                        prefixText: '\$',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(
                  labelText: 'Initial Stock',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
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
      ),
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final product = Product(
        id: widget.product?.id ?? const Uuid().v4(),
        name: _nameController.text,
        description: _descController.text,
        sku: _skuController.text,
        type: _selectedType,
        uom: _selectedUom!,
        purchasePrice: double.tryParse(_purchasePriceController.text) ?? 0.0,
        salesPrice: double.tryParse(_salesPriceController.text) ?? 0.0,
        currentStock: double.tryParse(_stockController.text) ?? 0.0,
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
