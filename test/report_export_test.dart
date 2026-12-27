import 'package:algo_tailor/features/reports/presentation/export/report_export.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const export = ReportExport(
    title: 'Cash book',
    summary: [
      {'label': 'Opening', 'value': 100},
      {'label': 'Closing', 'value': 40.5},
    ],
    columns: [
      {'key': 'voucher_no', 'label': 'Voucher'},
      {'key': 'amount', 'label': 'Amount'},
      {'key': 'name', 'label': 'Name'},
    ],
    rows: [
      {'voucher_no': 'TW-1', 'amount': 60, 'name': 'آشا'},
    ],
  );

  test('excel file keeps the title, totals and row', () {
    final book = Excel.decodeBytes(export.workbook());
    final sheet = book.tables['Cash book']!;
    String textAt(int row, int column) => '${sheet.rows[row][column]?.value}';

    expect(textAt(0, 0), 'Cash book');
    expect(textAt(2, 0), 'Opening');
    expect(sheet.rows[3][0]?.value, const IntCellValue(100));
    expect(sheet.rows[3][1]?.value, const DoubleCellValue(40.5));
    expect(textAt(5, 0), 'Voucher');
    expect(textAt(6, 0), 'TW-1');
    expect(sheet.rows[6][1]?.value, const IntCellValue(60));
    expect(textAt(6, 2), 'آشا');
  });

  test('pdf starts as a pdf document', () async {
    final bytes = await export.pdf();
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('file names use the report title', () {
    expect(export.fileName('xlsx'), 'cash-book.xlsx');
    expect(export.fileName('pdf'), 'cash-book.pdf');
  });
}
