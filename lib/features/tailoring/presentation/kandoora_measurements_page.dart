import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/measurements.dart';
import 'kandoora_diagram.dart';
import 'kandoora_style_panel.dart';
import 'measurement_cubit.dart';
import 'stitching_panel.dart';

class KandooraMeasurementsPage extends StatelessWidget {
  const KandooraMeasurementsPage({
    super.key,
    required this.repository,
    required this.tenantId,
    required this.customerId,
    required this.customerName,
  });

  final TailoringRepository repository;
  final String tenantId;
  final String customerId;
  final String customerName;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        MeasurementCubit(repository, tenantId: tenantId, customerId: customerId)
          ..load(),
    child: _Workspace(customerName: customerName),
  );
}

class _Workspace extends StatefulWidget {
  const _Workspace({required this.customerName});
  final String customerName;

  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  static const _teal = Color(0xff155e53);
  String? _active;
  bool _allowPop = false;
  bool _confirming = false;

  Future<bool> _confirm(String title, String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep editing'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _close(MeasurementState state) async {
    if (_confirming || state.busy) return;
    _confirming = true;
    final confirmed =
        !state.dirty ||
        await _confirm(
          'Discard changes?',
          'Unsaved measurements will be lost.',
        );
    _confirming = false;
    if (!confirmed || !mounted) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _reuse(MeasurementRevision revision) async {
    final cubit = context.read<MeasurementCubit>();
    if (cubit.state.dirty &&
        !await _confirm(
          'Replace current entries?',
          'This loads previous measurements, styles, stitching services and instructions. The old record is not changed.',
        )) {
      return;
    }
    if (mounted) cubit.usePrevious(revision);
  }

  Future<void> _reuseStyle(MeasurementRevision revision) async {
    final cubit = context.read<MeasurementCubit>();
    if (cubit.state.style.selections.isNotEmpty &&
        !await _confirm(
          'Replace current styles?',
          'Your measurement values and special instructions will stay unchanged.',
        )) {
      return;
    }
    if (mounted) cubit.usePreviousStyle(revision);
  }

  Future<void> _showHistory(MeasurementState state) async {
    final selected = await showDialog<MeasurementRevision>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Measurement history'),
        content: SizedBox(
          width: 420,
          height: 340,
          child: ListView.builder(
            itemCount: state.history.length,
            itemBuilder: (context, index) {
              final revision = state.history[index];
              final local = revision.createdAt.toLocal();
              final l10n = MaterialLocalizations.of(context);
              return ListTile(
                title: Text(
                  '${l10n.formatMediumDate(local)} · ${l10n.formatTimeOfDay(TimeOfDay.fromDateTime(local))}',
                ),
                subtitle: Text(
                  '${revision.values.length} measurements · ${revision.style.selections.length} styles · Template v${revision.templateVersion}${revision.notes.isEmpty ? '' : '\n${revision.notes}'}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(context, revision),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
    if (selected != null && mounted) await _reuse(selected);
  }

  Future<void> _configure(MeasurementState state) async {
    if (state.dirty &&
        !await _confirm(
          'Change measurement fields?',
          'Disabling a field removes its unsaved entry. Saved history stays unchanged.',
        )) {
      return;
    }
    if (!mounted) return;
    final fields = state.template!.fields.toList();
    final result = await showDialog<List<MeasurementField>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Kandoora measurement template'),
          content: SizedBox(
            width: 480,
            height: 460,
            child: ListView(
              children: [
                const Text(
                  'Choose the fields used by your shop. Circumference values represent the full garment, not flat width.',
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < fields.length; index++)
                  Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          title: Text(fields[index].label),
                          value: fields[index].enabled,
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (value) => setDialogState(() {
                            fields[index] = fields[index].copyWith(
                              enabled: value ?? false,
                            );
                          }),
                        ),
                      ),
                      Checkbox(
                        value: fields[index].required,
                        onChanged: fields[index].enabled
                            ? (value) => setDialogState(() {
                                fields[index] = fields[index].copyWith(
                                  required: value ?? false,
                                );
                              })
                            : null,
                      ),
                      const Text('Required'),
                    ],
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: fields.any((f) => f.enabled)
                  ? () => Navigator.pop(context, fields)
                  : null,
              child: const Text('Apply template'),
            ),
          ],
        ),
      ),
    );
    if (result != null && mounted)
      await context.read<MeasurementCubit>().updateTemplate(result);
  }

  Future<void> _addStyle(String groupId) async {
    final controller = TextEditingController();
    final label = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a style'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (label != null && label.trim().isNotEmpty && mounted) {
      await context.read<MeasurementCubit>().addStyleOption(groupId, label);
    }
  }

  Future<void> _editPrices(MeasurementState state) async {
    final next = await showStitchingPriceEditor(
      context,
      state.serviceCatalogue,
    );
    if (next != null && mounted) {
      await context.read<MeasurementCubit>().updateServices(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final light = base.brightness == Brightness.light;
    final accent = light ? _teal : const Color(0xff83d4c5);
    return Theme(
      data: base.copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _teal,
          brightness: base.brightness,
        ),
      ),
      child: BlocConsumer<MeasurementCubit, MeasurementState>(
        listenWhen: (previous, current) =>
            current.message != null && previous.message != current.message,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
        },
        builder: (context, state) {
          final cubit = context.read<MeasurementCubit>();
          final template = state.template;
          final theme = Theme.of(context);
          return PopScope(
            canPop: _allowPop || (!state.dirty && !state.busy),
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _close(state);
            },
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.f10): () {
                  cubit.save();
                },
                const SingleActivator(LogicalKeyboardKey.escape): () {
                  _close(state);
                },
              },
              child: Focus(
                autofocus: true,
                child: Scaffold(
                  appBar: AppBar(
                    automaticallyImplyLeading: false,
                    leading: IconButton(
                      onPressed: state.busy ? null : () => _close(state),
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Back to customers',
                    ),
                    title: const Text('Kandoora measurements'),
                    actions: [
                      IconButton(
                        tooltip: 'Measurement template',
                        onPressed: state.busy || template == null
                            ? null
                            : () => _configure(state),
                        icon: const Icon(Icons.tune),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                  body: template == null
                      ? Center(
                          child: state.busy
                              ? const CircularProgressIndicator()
                              : OutlinedButton(
                                  onPressed: cubit.load,
                                  child: const Text(
                                    'Retry loading measurements',
                                  ),
                                ),
                        )
                      : Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Icon(Icons.person_outline, color: accent),
                                  Text(
                                    widget.customerName,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  OutlinedButton.icon(
                                    onPressed:
                                        state.history.isEmpty || state.busy
                                        ? null
                                        : () => _reuse(state.history.first),
                                    icon: const Icon(Icons.history),
                                    label: const Text(
                                      'Use previous measurements & styles',
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed:
                                        state.history.isEmpty || state.busy
                                        ? null
                                        : () => _showHistory(state),
                                    icon: const Icon(Icons.list_alt),
                                    label: Text(
                                      'History (${state.history.length})',
                                    ),
                                  ),
                                  const Text('Finished garment'),
                                  SegmentedButton<MeasurementUnit>(
                                    segments: const [
                                      ButtonSegment(
                                        value: MeasurementUnit.inch,
                                        label: Text('Inch'),
                                      ),
                                      ButtonSegment(
                                        value: MeasurementUnit.centimetre,
                                        label: Text('CM'),
                                      ),
                                    ],
                                    selected: {state.unit},
                                    onSelectionChanged: state.busy
                                        ? null
                                        : (selection) =>
                                              cubit.changeUnit(selection.first),
                                  ),
                                ],
                              ),
                            ),
                            if (state.busy)
                              const LinearProgressIndicator(minHeight: 2),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final wide = constraints.maxWidth >= 1280;
                                  final diagram = _diagram(
                                    state,
                                    accent,
                                    theme,
                                  );
                                  final notes = _SyncedInput(
                                    key: const ValueKey('notes'),
                                    value: state.notes,
                                    enabled: !state.busy,
                                    onChanged: cubit.editNotes,
                                    lines: 4,
                                    label: 'Special instructions',
                                  );
                                  final last = state.history.isEmpty
                                      ? null
                                      : state.history.first;
                                  final sidePanel = Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      KandooraStylePanel(
                                        style: state.style,
                                        catalogue: state.catalogue,
                                        enabled: !state.busy,
                                        onChanged: cubit.editStyle,
                                        onAddOption: state.busy
                                            ? null
                                            : (groupId) => _addStyle(groupId),
                                        onReuseStyle:
                                            last == null ||
                                                last.style.toValues().isEmpty ||
                                                state.style.sameAs(last.style)
                                            ? null
                                            : () => _reuseStyle(last),
                                      ),
                                      const SizedBox(height: 12),
                                      StitchingPanel(
                                        selection: state.stitching,
                                        available: state.serviceCatalogue,
                                        enabled: !state.busy,
                                        onAdd: cubit.addStitching,
                                        onRemove: cubit.removeStitching,
                                        onEditPrices: () => _editPrices(state),
                                      ),
                                      const SizedBox(height: 12),
                                      notes,
                                    ],
                                  );
                                  return SingleChildScrollView(
                                    padding: const EdgeInsets.all(12),
                                    child: wide
                                        ? Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Expanded(child: diagram),
                                              const SizedBox(width: 12),
                                              SizedBox(
                                                width: 200,
                                                child: sidePanel,
                                              ),
                                            ],
                                          )
                                        : Column(
                                            children: [
                                              diagram,
                                              const SizedBox(height: 12),
                                              ConstrainedBox(
                                                constraints:
                                                    const BoxConstraints(
                                                      maxWidth: 440,
                                                    ),
                                                child: sidePanel,
                                              ),
                                            ],
                                          ),
                                  );
                                },
                              ),
                            ),
                            if (state.errors.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Text(
                                  'Correct highlighted measurement fields.',
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                alignment: WrapAlignment.end,
                                children: [
                                  Text(
                                    'Tab / Enter: next measurement · Dashed guides: full circumference',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  OutlinedButton(
                                    onPressed: state.busy
                                        ? null
                                        : () => _close(state),
                                    child: Text(
                                      state.dirty ? 'Cancel Esc' : 'Close Esc',
                                    ),
                                  ),
                                  FilledButton.icon(
                                    key: const ValueKey('save-measurements'),
                                    onPressed: state.busy || !state.dirty
                                        ? null
                                        : cubit.save,
                                    icon: const Icon(Icons.save_outlined),
                                    label: const Text('Save F10'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _diagram(MeasurementState state, Color accent, ThemeData theme) {
    final fields = state.template!.activeFields.toList();
    final cubit = context.read<MeasurementCubit>();
    final labels = {
      for (final group in state.catalogue.groups)
        if (state.style.extras.containsKey(group.id))
          group.id:
              group.optionById(state.style.extras[group.id]!)?.label ??
              state.style.extras[group.id]!,
    };
    final chosen = [
      for (final group in state.catalogue.groups)
        '${group.label}: ${group.optionById(state.style.toValues()[group.id] ?? '')?.label ?? 'Not specified'}',
    ].join('   ·   ');
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Check this drawing with the tailor. Dashed rings are full circumferences. A custom style is named on the front; built-in styles redraw the collar, cuff, pocket, or tassel.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(chosen, style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                margin: EdgeInsets.only(
                  left: constraints.maxWidth > 1040
                      ? (constraints.maxWidth - 1040) / 2
                      : 0,
                ),
                width: 1040,
                height: 550,
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.surfaceContainerLow,
                ),
                child: FocusTraversalGroup(
                  policy: OrderedTraversalPolicy(),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: KandooraDiagramPainter(
                            fields: fields,
                            active: _active,
                            outline: theme.brightness == Brightness.light
                                ? const Color(0xff607476)
                                : const Color(0xff9eaeaf),
                            fabric: theme.brightness == Brightness.light
                                ? Colors.white
                                : const Color(0xffdce5e5),
                            highlight: accent,
                            style: state.style,
                            styleLabels: labels,
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 160,
                        top: 12,
                        child: Text(
                          'FRONT',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Positioned(
                        left: 602,
                        top: 12,
                        child: Text(
                          'BACK',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      for (final (index, field) in fields.indexed)
                        if (kandooraAnchors.containsKey(field.id))
                          Positioned(
                            left: kandooraAnchors[field.id]!.input.dx,
                            top: kandooraAnchors[field.id]!.input.dy,
                            width: 116,
                            child: FocusTraversalOrder(
                              order: NumericFocusOrder(index.toDouble()),
                              child: _MeasurementInput(
                                key: ValueKey(field.id),
                                field: field,
                                value: state.draft[field.id] ?? '',
                                error: state.errors[field.id],
                                accent: accent,
                                enabled: !state.busy,
                                active: _active == field.id,
                                onFocus: (focused) {
                                  if (focused) {
                                    setState(() => _active = field.id);
                                  } else if (_active == field.id) {
                                    setState(() => _active = null);
                                  }
                                },
                                onChanged: (value) =>
                                    cubit.edit(field.id, value),
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementInput extends StatelessWidget {
  const _MeasurementInput({
    super.key,
    required this.field,
    required this.value,
    required this.error,
    required this.accent,
    required this.enabled,
    required this.active,
    required this.onFocus,
    required this.onChanged,
  });

  final MeasurementField field;
  final String value;
  final String? error;
  final Color accent;
  final bool enabled;
  final bool active;
  final ValueChanged<bool> onFocus;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => _SyncedInput(
    value: value,
    enabled: enabled,
    onChanged: onChanged,
    onFocus: onFocus,
    label: field.label,
    error: error,
    accent: accent,
    active: active,
    compact: true,
  );
}

class _SyncedInput extends StatefulWidget {
  const _SyncedInput({
    super.key,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.onFocus,
    this.label,
    this.error,
    this.accent,
    this.active = false,
    this.compact = false,
    this.lines = 1,
  });

  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final ValueChanged<bool>? onFocus;
  final String? label;
  final String? error;
  final Color? accent;
  final bool active;
  final bool compact;
  final int lines;

  @override
  State<_SyncedInput> createState() => _SyncedInputState();
}

class _SyncedInputState extends State<_SyncedInput> {
  late final TextEditingController _controller;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focus = FocusNode()..addListener(_onFocus);
  }

  void _onFocus() {
    widget.onFocus?.call(_focus.hasFocus);
    if (widget.compact && _focus.hasFocus) {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    }
  }

  @override
  void didUpdateWidget(covariant _SyncedInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focus,
    enabled: widget.enabled,
    maxLines: widget.lines,
    decoration: InputDecoration(
      isDense: true,
      labelText: widget.compact ? null : widget.label,
      contentPadding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      border: const OutlineInputBorder(),
    ),
    textAlign: widget.compact ? TextAlign.center : TextAlign.start,
    textInputAction: widget.compact
        ? TextInputAction.next
        : TextInputAction.newline,
    onEditingComplete: widget.compact
        ? () => FocusScope.of(context).nextFocus()
        : null,
    onChanged: widget.onChanged,
  );
}
