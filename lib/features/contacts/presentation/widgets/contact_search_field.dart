import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/popup_editor.dart';
import '../../domain/entities/contact.dart';
import '../bloc/contact_bloc.dart';
import '../contact_search.dart';
import '../pages/add_edit_contact_page.dart';

/// Search field for one contact type, with a create action when none match.
class ContactSearchField extends StatefulWidget {
  final ContactType type;
  final ValueChanged<Contact?> onChanged;

  const ContactSearchField({
    super.key,
    required this.type,
    required this.onChanged,
  });

  @override
  State<ContactSearchField> createState() => _ContactSearchFieldState();
}

class _ContactSearchFieldState extends State<ContactSearchField> {
  final List<Contact> _contacts = [];
  TextEditingController? _fieldController;
  Contact? _selected;
  String? _pendingName;
  int _createVersion = 0;
  int _failureVersion = 0;
  bool _loaded = false;
  bool _applyingSelection = false;
  bool _reportedSaveFailure = false;

  String get _noun => widget.type.displayName.toLowerCase();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContactBloc, ContactState>(
      listener: (context, state) {
        if (state is ContactLoaded) _remember(state.contacts);
        _resolveCreated();
      },
      builder: (context, state) {
        if (state is ContactLoaded) _remember(state.contacts);
        final status = _helper(state);
        return LayoutBuilder(
          builder: (context, constraints) {
            return Autocomplete<ContactSearchOption>(
              displayStringForOption: (option) => switch (option) {
                ContactResultOption(:final contact) => contact.name,
                CreateContactOption(:final name) => name,
              },
              optionsBuilder: (value) {
                if (!_loaded) {
                  return const Iterable<ContactSearchOption>.empty();
                }
                final hit = searchContacts(_contacts, value.text);
                return [
                  for (final contact in hit.matches)
                    ContactResultOption(contact),
                  if (hit.createName != null)
                    CreateContactOption(hit.createName!),
                ];
              },
              onSelected: _onOption,
              fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                _fieldController = controller;
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    labelText: widget.type.displayName,
                    hintText: 'Name, phone, or tax ID',
                    border: const OutlineInputBorder(),
                    helper: status == null
                        ? null
                        : Semantics(liveRegion: true, child: Text(status)),
                    suffixIcon: _selected == null
                        ? const Icon(Icons.search)
                        : IconButton(
                            tooltip: 'Clear $_noun',
                            onPressed: _clear,
                            icon: const Icon(Icons.close),
                          ),
                  ),
                  onChanged: _onTextChanged,
                  onFieldSubmitted: (_) => onSubmitted(),
                  validator: _validate,
                );
              },
              optionsViewBuilder: (context, onSelected, options) {
                return _ContactOptions(
                  maxWidth: constraints.maxWidth,
                  noun: _noun,
                  options: options,
                  onSelected: onSelected,
                  detail: _detail,
                );
              },
            );
          },
        );
      },
    );
  }

  void _remember(List<Contact> contacts) {
    _loaded = true;
    _contacts
      ..clear()
      ..addAll(contacts.where((contact) => contact.type == widget.type));
  }

  String? _helper(ContactState state) {
    if (_pendingName != null) return 'Saving the new $_noun...';
    if (!_loaded && state is! ContactError) return 'Loading ${_noun}s...';
    if (state is ContactError && _contacts.isEmpty) {
      return "Couldn't load ${_noun}s";
    }
    return null;
  }

  String? _validate(String? _) {
    if (_pendingName != null) return 'Saving the new $_noun...';
    if (_selected == null) return 'Select a $_noun';
    return null;
  }

  void _onTextChanged(String text) {
    if (_applyingSelection) return;
    if (_pendingName != null && text.trim().toLowerCase() != _pendingName) {
      setState(() => _pendingName = null);
    }
    if (_selected != null && text != _selected!.name) {
      setState(() => _selected = null);
      widget.onChanged(null);
    }
  }

  void _clear() {
    _applyingSelection = true;
    _fieldController?.clear();
    _applyingSelection = false;
    setState(() {
      _selected = null;
      _pendingName = null;
    });
    widget.onChanged(null);
  }

  void _onOption(ContactSearchOption option) {
    switch (option) {
      case ContactResultOption(:final contact):
        setState(() => _selected = contact);
        widget.onChanged(contact);
      case CreateContactOption(:final name):
        _openCreate(name);
    }
  }

  Future<void> _openCreate(String name) async {
    final bloc = context.read<ContactBloc>();
    final version = bloc.createdContactVersion;
    final failures = bloc.createFailureVersion;
    final contactKey = GlobalKey<AddEditContactPageState>();
    // A returned contact only means the form was submitted. Its id is still
    // the client id, so the saved record comes from [ContactBloc.createdContact].
    final submitted = await PopupEditor.show<Contact>(
      context: context,
      title: 'Add Contact',
      onSave: () => contactKey.currentState?.save(),
      child: BlocProvider.value(
        value: bloc,
        child: AddEditContactPage(
          key: contactKey,
          initialName: name,
          initialType: widget.type,
          lockType: true,
        ),
      ),
    );
    if (!mounted || submitted == null) return;
    if (bloc.createFailureVersion != failures) {
      _reportSaveFailure();
      return;
    }
    final saved = bloc.createdContact;
    if (bloc.createdContactVersion != version &&
        saved != null &&
        saved.type == widget.type) {
      _applySelection(saved);
      return;
    }
    setState(() {
      _pendingName = submitted.name.trim().toLowerCase();
      _createVersion = version;
      _failureVersion = failures;
    });
  }

  void _reportSaveFailure() {
    if (_reportedSaveFailure) return;
    _reportedSaveFailure = true;
    setState(() => _pendingName = null);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Couldn't save the $_noun")));
  }

  void _resolveCreated() {
    if (_pendingName == null) return;
    final bloc = context.read<ContactBloc>();
    if (bloc.createFailureVersion != _failureVersion) {
      _reportSaveFailure();
      return;
    }
    if (bloc.createdContactVersion == _createVersion) return;
    final saved = bloc.createdContact;
    if (saved == null || saved.type != widget.type) {
      setState(() => _pendingName = null);
      return;
    }
    _applySelection(saved);
  }

  void _applySelection(Contact contact) {
    _applyingSelection = true;
    _fieldController?.value = TextEditingValue(
      text: contact.name,
      selection: TextSelection.collapsed(offset: contact.name.length),
    );
    _applyingSelection = false;
    setState(() {
      _selected = contact;
      _pendingName = null;
    });
    widget.onChanged(contact);
  }

  Widget? _detail(Contact contact) {
    final parts = <String>[
      if (contact.phone != null && contact.phone!.isNotEmpty) contact.phone!,
      if (contact.city != null && contact.city!.isNotEmpty) contact.city!,
      if ((contact.phone == null || contact.phone!.isEmpty) &&
          contact.email != null &&
          contact.email!.isNotEmpty)
        contact.email!,
      if (contact.taxId != null && contact.taxId!.isNotEmpty) contact.taxId!,
    ];
    if (parts.isEmpty) return null;
    return Text(parts.take(2).join(' · '));
  }
}

sealed class ContactSearchOption {
  const ContactSearchOption();
}

class ContactResultOption extends ContactSearchOption {
  final Contact contact;
  const ContactResultOption(this.contact);
}

class CreateContactOption extends ContactSearchOption {
  final String name;
  const CreateContactOption(this.name);
}

class _ContactOptions extends StatefulWidget {
  final double maxWidth;
  final String noun;
  final Iterable<ContactSearchOption> options;
  final AutocompleteOnSelected<ContactSearchOption> onSelected;
  final Widget? Function(Contact contact) detail;

  const _ContactOptions({
    required this.maxWidth,
    required this.noun,
    required this.options,
    required this.onSelected,
    required this.detail,
  });

  @override
  State<_ContactOptions> createState() => _ContactOptionsState();
}

class _ContactOptionsState extends State<_ContactOptions> {
  final ScrollController _scrollController = ScrollController();
  final List<GlobalKey> _keys = [];
  int? _highlighted;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final index = AutocompleteHighlightedOption.of(context);
    if (index == _highlighted) return;
    _highlighted = index;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || index >= _keys.length) return;
      final highlighted = _keys[index].currentContext;
      if (highlighted == null) return;
      Scrollable.ensureVisible(highlighted, alignment: 0.5);
    });
  }

  GlobalKey _keyFor(int index) {
    while (_keys.length <= index) {
      _keys.add(GlobalKey());
    }
    return _keys[index];
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = AutocompleteHighlightedOption.of(context);
    return Align(
      alignment: Alignment.topLeft,
      child: Material(
        elevation: 4,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: widget.maxWidth,
            maxHeight: 240,
          ),
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: widget.options.length,
            itemBuilder: (context, index) {
              final option = widget.options.elementAt(index);
              return KeyedSubtree(
                key: _keyFor(index),
                child: switch (option) {
                  ContactResultOption(:final contact) => ListTile(
                    selected: highlighted == index,
                    selectedTileColor: Theme.of(context).focusColor,
                    title: Text(contact.name),
                    subtitle: widget.detail(contact),
                    onTap: () => widget.onSelected(option),
                  ),
                  CreateContactOption(:final name) => ListTile(
                    selected: highlighted == index,
                    selectedTileColor: Theme.of(context).focusColor,
                    leading: const Icon(Icons.person_add_outlined),
                    title: Text('Create ${widget.noun} "$name"'),
                    onTap: () => widget.onSelected(option),
                  ),
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
