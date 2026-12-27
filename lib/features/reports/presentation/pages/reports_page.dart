import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';

import '../../../../core/constants/constants.dart';
import '../export/report_export.dart';

class ReportDefinition {
  final String title;
  final String path;
  final String filter;
  final String group;

  const ReportDefinition({
    required this.title,
    required this.path,
    required this.filter,
    required this.group,
  });
}

const reportDefinitions = <ReportDefinition>[
  ReportDefinition(
    title: 'Tailor work order register',
    path: ApiConstants.tailorWorkOrderReport,
    filter: 'range',
    group: 'Work orders',
  ),
  ReportDefinition(
    title: 'Delivery due',
    path: ApiConstants.deliveryDueReport,
    filter: 'as_of',
    group: 'Work orders',
  ),
  ReportDefinition(
    title: 'Customer amount due',
    path: ApiConstants.customerAmountDueReport,
    filter: 'none',
    group: 'Amounts due',
  ),
  ReportDefinition(
    title: 'Tailor amount due',
    path: ApiConstants.tailorAmountDueReport,
    filter: 'none',
    group: 'Amounts due',
  ),
  ReportDefinition(
    title: 'Finished-item sales',
    path: ApiConstants.finishedItemSalesReport,
    filter: 'range',
    group: 'Items',
  ),
  ReportDefinition(
    title: 'Raw material issued',
    path: ApiConstants.rawMaterialIssuedReport,
    filter: 'range',
    group: 'Items',
  ),
  ReportDefinition(
    title: 'Stock',
    path: ApiConstants.stockReport,
    filter: 'as_of',
    group: 'Items',
  ),
  ReportDefinition(
    title: 'Ledger statement',
    path: ApiConstants.ledgerStatementReport,
    filter: 'ledger',
    group: 'Books',
  ),
  ReportDefinition(
    title: 'Cash book',
    path: ApiConstants.cashBookReport,
    filter: 'range',
    group: 'Books',
  ),
  ReportDefinition(
    title: 'Bank book',
    path: ApiConstants.bankBookReport,
    filter: 'range',
    group: 'Books',
  ),
  ReportDefinition(
    title: 'Day book',
    path: ApiConstants.dayBookReport,
    filter: 'range',
    group: 'Books',
  ),
  ReportDefinition(
    title: 'Bill-wise outstanding',
    path: ApiConstants.billWiseOutstandingReport,
    filter: 'none',
    group: 'Amounts due',
  ),
];

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  ReportDefinition? _selected;
  final _from = TextEditingController();
  final _to = TextEditingController();
  final _asOf = TextEditingController();
  List<Map<String, dynamic>> _ledgers = [];
  int? _ledgerId;
  Map<String, dynamic>? _report;
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    _asOf.dispose();
    super.dispose();
  }

  Future<void> _open(ReportDefinition report) async {
    if (_selected?.path == report.path) return;
    setState(() {
      _selected = report;
      _report = null;
      _error = null;
    });
    if (report.filter == 'ledger' && _ledgers.isEmpty) {
      await _loadLedgers();
    }
  }

  Future<void> _loadLedgers() async {
    try {
      final response = await context.read<Dio>().get(
        ApiConstants.accountsEndpoint,
      );
      final rows = response.data;
      if (rows is! List) return;
      setState(() {
        _ledgers = rows.whereType<Map>().map((row) {
          return Map<String, dynamic>.from(row);
        }).toList();
      });
    } catch (error) {
      setState(() => _error = _message(error));
    }
  }

  Future<void> _run() async {
    final selected = _selected;
    if (selected == null) return;
    final query = <String, dynamic>{};
    if (selected.filter == 'range' || selected.filter == 'ledger') {
      if (_from.text.trim().isNotEmpty) query['from'] = _from.text.trim();
      if (_to.text.trim().isNotEmpty) query['to'] = _to.text.trim();
    }
    if (selected.filter == 'as_of' && _asOf.text.trim().isNotEmpty) {
      query['as_of'] = _asOf.text.trim();
    }
    if (selected.filter == 'ledger') {
      if (_ledgerId == null) {
        setState(() => _error = 'Choose a ledger.');
        return;
      }
      query['ledger_id'] = _ledgerId;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await context.read<Dio>().get(
        selected.path,
        queryParameters: query,
      );
      setState(() {
        _report = Map<String, dynamic>.from(response.data as Map);
      });
    } catch (error) {
      setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool get _canExport => _report != null && !_loading;

  ReportExport? get _export {
    final selected = _selected;
    final report = _report;
    if (selected == null || report == null) return null;
    List<Map<String, dynamic>> maps(Object? value) {
      return ((value as List?) ?? const [])
          .whereType<Map>()
          .map(Map<String, dynamic>.from)
          .toList();
    }

    return ReportExport(
      title: selected.title,
      summary: maps(report['summary']),
      columns: maps(report['columns']),
      rows: maps(report['rows']),
    );
  }

  Future<void> _exportExcel() async {
    final export = _export;
    if (export == null) return;
    try {
      await _save(
        export.workbook(),
        export.fileName('xlsx'),
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        const XTypeGroup(label: 'Excel', extensions: ['xlsx']),
      );
    } catch (_) {
      _showExportError();
    }
  }

  Future<void> _exportPdf() async {
    final export = _export;
    if (export == null) return;
    try {
      await _save(
        await export.pdf(),
        export.fileName('pdf'),
        'application/pdf',
        const XTypeGroup(label: 'PDF', extensions: ['pdf']),
      );
    } catch (_) {
      _showExportError();
    }
  }

  Future<void> _print() async {
    final export = _export;
    if (export == null) return;
    try {
      final bytes = await export.pdf();
      await Printing.layoutPdf(
        name: export.title,
        onLayout: (format) async => bytes,
      );
    } catch (_) {
      _showExportError();
    }
  }

  Future<void> _save(
    Uint8List bytes,
    String name,
    String mimeType,
    XTypeGroup type,
  ) async {
    final location = await getSaveLocation(
      suggestedName: name,
      acceptedTypeGroups: [type],
    );
    if (location == null) return;
    final file = XFile.fromData(bytes, mimeType: mimeType, name: name);
    await file.saveTo(location.path);
  }

  void _showExportError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('The report could not be exported.')),
    );
  }

  String _message(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['error'] is String) {
        return data['error'] as String;
      }
    }
    return 'The report could not be loaded.';
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final selected = _selected;
    if (!wide) {
      if (selected == null) return _catalog();
      return _viewer(selected, showBack: true);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 280,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: _catalog(),
          ),
        ),
        Expanded(
          child: selected == null
              ? const Center(child: Text('Choose a report.'))
              : _viewer(selected, showBack: false),
        ),
      ],
    );
  }

  Widget _catalog() {
    final theme = Theme.of(context);
    final groups = <String>[];
    for (final report in reportDefinitions) {
      if (!groups.contains(report.group)) groups.add(report.group);
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        for (final group in groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 4),
            child: Semantics(
              header: true,
              child: Text(
                group,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          for (final report in reportDefinitions)
            if (report.group == group)
              ListTile(
                selected: _selected?.path == report.path,
                selectedTileColor: theme.colorScheme.secondaryContainer,
                title: Text(report.title),
                onTap: () => _open(report),
              ),
        ],
      ],
    );
  }

  Widget _viewer(ReportDefinition selected, {required bool showBack}) {
    final theme = Theme.of(context);
    final columns = ((_report?['columns'] as List?) ?? [])
        .whereType<Map>()
        .map((column) => Map<String, dynamic>.from(column))
        .toList();
    final rows = ((_report?['rows'] as List?) ?? [])
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
    final summary = ((_report?['summary'] as List?) ?? [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  tooltip: 'All reports',
                  onPressed: () => setState(() => _selected = null),
                  icon: const Icon(Icons.arrow_back),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: showBack ? 0 : 8),
                  child: Text(
                    selected.title,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ..._filterFields(selected),
              FilledButton(
                onPressed: _loading ? null : _run,
                child: const Text('Run'),
              ),
              TextButton(
                onPressed: _canExport ? _exportExcel : null,
                child: const Text('Excel'),
              ),
              TextButton(
                onPressed: _canExport ? _exportPdf : null,
                child: const Text('PDF'),
              ),
              TextButton(
                onPressed: _canExport ? _print : null,
                child: const Text('Print'),
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        if (_loading) const LinearProgressIndicator(),
        if (summary.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Wrap(
              spacing: 28,
              runSpacing: 12,
              children: [
                for (final item in summary)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item['label']}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '${item['value'] ?? ''}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        Expanded(child: _grid(columns, rows)),
      ],
    );
  }

  Widget _grid(
    List<Map<String, dynamic>> columns,
    List<Map<String, dynamic>> rows,
  ) {
    if (_report == null) {
      final needsFilters = _selected?.filter != 'none';
      return Center(
        child: Text(
          needsFilters
              ? 'Set the filters, then run the report.'
              : 'Run the report.',
        ),
      );
    }
    if (rows.isEmpty || columns.isEmpty) {
      return const Center(child: Text('No rows.'));
    }
    final theme = Theme.of(context);
    return Scrollbar(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: WidgetStatePropertyAll(
              theme.colorScheme.surfaceContainerHighest,
            ),
            columns: [
              for (var index = 0; index < columns.length; index++)
                DataColumn(
                  label: Text('${columns[index]['label']}'),
                  numeric: _numericColumn(columns[index]['key'], rows),
                ),
            ],
            rows: [
              for (final row in rows)
                DataRow(
                  cells: [
                    for (var index = 0; index < columns.length; index++)
                      DataCell(
                        Text(
                          _cell(row[columns[index]['key']]),
                          style: index == 0
                              ? const TextStyle(fontWeight: FontWeight.w600)
                              : null,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _filterFields(ReportDefinition selected) {
    if (selected.filter == 'none') return const [];
    if (selected.filter == 'as_of') {
      return [
        SizedBox(
          width: 200,
          child: TextField(
            controller: _asOf,
            decoration: const InputDecoration(
              labelText: 'As of (YYYY-MM-DD)',
              isDense: true,
            ),
          ),
        ),
      ];
    }
    return [
      if (selected.filter == 'ledger')
        DropdownButton<int>(
          hint: const Text('Ledger'),
          value: _ledgerId,
          items: [
            for (final ledger in _ledgers)
              if (_ledgerIdOf(ledger) case final int id)
                DropdownMenuItem<int>(
                  value: id,
                  child: Text(
                    '${ledger['ledgerName'] ?? ledger['ledger_name'] ?? ''}',
                  ),
                ),
          ],
          onChanged: (value) => setState(() => _ledgerId = value),
        ),
      SizedBox(
        width: 160,
        child: TextField(
          controller: _from,
          decoration: const InputDecoration(labelText: 'From', isDense: true),
        ),
      ),
      SizedBox(
        width: 160,
        child: TextField(
          controller: _to,
          decoration: const InputDecoration(labelText: 'To', isDense: true),
        ),
      ),
    ];
  }

  bool _numericColumn(Object? key, List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return false;
    var sawNumber = false;
    for (final row in rows) {
      final value = row[key];
      if (value == null || value == '') continue;
      if (value is! num && num.tryParse('$value') == null) return false;
      sawNumber = true;
    }
    return sawNumber;
  }

  String _cell(Object? value) {
    if (value == null) return '';
    return '$value';
  }

  int? _ledgerIdOf(Map<String, dynamic> ledger) {
    final value = ledger['ledgerId'] ?? ledger['ledger_id'];
    if (value is int) return value;
    return int.tryParse('$value');
  }
}
