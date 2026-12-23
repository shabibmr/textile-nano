import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:algo_tailor/features/tailoring/data/preview_tailoring_repository.dart';
import 'package:algo_tailor/features/tailoring/domain/measurements.dart';
import 'package:algo_tailor/features/tailoring/presentation/kandoora_measurements_page.dart';
import 'package:algo_tailor/features/tailoring/presentation/kandoora_diagram.dart';

void main() {
  testWidgets('editable overlays save through F10 and expose prior history', (tester) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = PreviewTailoringRepository();
    await tester.pumpWidget(MaterialApp(home: KandooraMeasurementsPage(
      repository: repository, tenantId: 'test-tenant',
      customerId: 'test-customer', customerName: 'Test customer',
    )));
    await tester.pumpAndSettle();
    expect(find.text('Kandoora measurements'), findsOneWidget);
    expect(find.textContaining('Preview only'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is KandooraDiagramPainter), findsOneWidget);
    for (final field in GarmentTemplate.kandoora().fields.where((f) => f.required)) {
      final input = find.descendant(
        of: find.byKey(ValueKey(field.id)), matching: find.byType(TextField),
      );
      expect(input, findsOneWidget, reason: field.id);
      await tester.ensureVisible(input);
      await tester.enterText(input, '20');
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await tester.pumpAndSettle();
    final history = await repository.history('test-tenant', 'test-customer', 'kandoora');
    expect(history, hasLength(1));
    expect(history.first.values['chest'], 508000);
    expect(find.text('History (1)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow view scrolls without losing overlay inputs', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: KandooraMeasurementsPage(
      repository: PreviewTailoringRepository(), tenantId: 'tenant',
      customerId: 'customer', customerName: 'Test customer',
    )));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chest')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
