import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ReportExport {
  final String title;
  final List<Map<String, dynamic>> summary;
  final List<Map<String, dynamic>> columns;
  final List<Map<String, dynamic>> rows;

  const ReportExport({
    required this.title,
    required this.summary,
    required this.columns,
    required this.rows,
  });

  String fileName(String extension) {
    final slug = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final base = slug.isEmpty ? 'report' : slug;
    return '$base.$extension';
  }

  Uint8List workbook() {
    final book = Excel.createExcel();
    final name = _sheetName(title);
    if (name != 'Sheet1') book.rename('Sheet1', name);
    final sheet = book[name];
    sheet.appendRow([TextCellValue(title)]);
    sheet.appendRow([TextCellValue('')]);
    if (summary.isNotEmpty) {
      sheet.appendRow([
        for (final item in summary) TextCellValue('${item['label'] ?? ''}'),
      ]);
      sheet.appendRow([for (final item in summary) _cell(item['value'])]);
      sheet.appendRow([TextCellValue('')]);
    }
    if (columns.isNotEmpty) {
      sheet.appendRow([
        for (final column in columns) TextCellValue('${column['label'] ?? ''}'),
      ]);
      for (final row in rows) {
        sheet.appendRow([
          for (final column in columns) _cell(row[column['key']]),
        ]);
      }
    }
    final bytes = book.encode();
    if (bytes == null) {
      throw StateError('The workbook could not be built.');
    }
    return Uint8List.fromList(bytes);
  }

  Future<Uint8List> pdf() async {
    final document = pw.Document(theme: await _pdfTheme());
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (context) => [
          pw.Text(title, style: pw.TextStyle(fontSize: 16)),
          pw.SizedBox(height: 8),
          if (summary.isNotEmpty)
            pw.Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                for (final item in summary)
                  pw.Text('${item['label'] ?? ''}: ${_text(item['value'])}'),
              ],
            ),
          pw.SizedBox(height: 12),
          if (columns.isEmpty)
            pw.Text('No rows.')
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headers: [
                for (final column in columns) '${column['label'] ?? ''}',
              ],
              data: [
                for (final row in rows)
                  [for (final column in columns) _text(row[column['key']])],
              ],
            ),
        ],
      ),
    );
    return document.save();
  }
}

pw.ThemeData? _pdfThemeCache;

Future<pw.ThemeData> _pdfTheme() async {
  final cached = _pdfThemeCache;
  if (cached != null) return cached;
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'),
  );
  final arabic = pw.Font.ttf(
    await rootBundle.load('assets/fonts/NotoSansArabic-Regular.ttf'),
  );
  final theme = pw.ThemeData.withFont(
    base: regular,
    bold: bold,
    fontFallback: [arabic],
  );
  _pdfThemeCache = theme;
  return theme;
}

String _sheetName(String title) {
  final cleaned = title.replaceAll(RegExp(r'[:\\/?*\[\]]'), ' ').trim();
  if (cleaned.isEmpty) return 'Report';
  return cleaned.length <= 31 ? cleaned : cleaned.substring(0, 31);
}

CellValue _cell(Object? value) {
  if (value == null || value == '') return TextCellValue('');
  if (value is int) return IntCellValue(value);
  if (value is num) return DoubleCellValue(value.toDouble());
  final text = '$value';
  final number = num.tryParse(text);
  if (number != null && !text.contains('-') && !text.contains(':')) {
    if (number is int) return IntCellValue(number);
    if (number == number.roundToDouble() && !text.contains('.')) {
      return IntCellValue(number.toInt());
    }
    return DoubleCellValue(number.toDouble());
  }
  return TextCellValue(text);
}

String _text(Object? value) {
  if (value == null) return '';
  return '$value';
}
