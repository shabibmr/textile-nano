import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/uom.dart';
import '../bloc/inventory_bloc.dart';

class UomSearchDropdown extends StatelessWidget {
  final Uom? initialValue;
  final ValueChanged<Uom> onSelected;
  final InputDecoration? decoration;

  const UomSearchDropdown({
    super.key,
    this.initialValue,
    required this.onSelected,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryBloc, InventoryState>(
      builder: (context, state) {
        List<Uom> uoms = [];
        if (state is InventoryLoaded) {
          uoms = state.uoms;
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            return Autocomplete<Uom>(
              initialValue: initialValue != null
                  ? TextEditingValue(text: initialValue!.name)
                  : null,
              displayStringForOption: (Uom option) => option.name,
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text == '') {
                  return const Iterable<Uom>.empty();
                }
                return uoms.where((Uom option) {
                  return option.name.toLowerCase().contains(
                        textEditingValue.text.toLowerCase(),
                      ) ||
                      option.symbol.toLowerCase().contains(
                        textEditingValue.text.toLowerCase(),
                      );
                });
              },
              onSelected: onSelected,
              fieldViewBuilder:
                  (
                    BuildContext context,
                    TextEditingController textEditingController,
                    FocusNode focusNode,
                    VoidCallback onFieldSubmitted,
                  ) {
                    return TextFormField(
                      controller: textEditingController,
                      focusNode: focusNode,
                      decoration:
                          decoration ??
                          const InputDecoration(
                            labelText: 'Unit of Measure',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.search),
                          ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Required';
                        }
                        // Optional: check if valid selection
                        return null;
                      },
                    );
                  },
              optionsViewBuilder:
                  (
                    BuildContext context,
                    AutocompleteOnSelected<Uom> onSelected,
                    Iterable<Uom> options,
                  ) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4.0,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (BuildContext context, int index) {
                              final Uom option = options.elementAt(index);
                              return ListTile(
                                title: Text(option.name),
                                subtitle: Text(option.symbol),
                                onTap: () {
                                  onSelected(option);
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
            );
          },
        );
      },
    );
  }
}
