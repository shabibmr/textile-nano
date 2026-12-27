import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:algo_tailor/features/tailoring/data/preview_tailoring_repository.dart';
import 'package:algo_tailor/features/tailoring/domain/measurements.dart';
import 'package:algo_tailor/features/tailoring/domain/kandoora_style.dart';
import 'package:algo_tailor/features/tailoring/presentation/kandoora_style_panel.dart';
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
    final diagram = find.byWidgetPredicate((w) => w is CustomPaint && w.painter is KandooraDiagramPainter);
    expect(diagram, findsOneWidget);
    expect(find.byType(KandooraStylePanel), findsOneWidget);
    final neckPicker = find.byKey(const ValueKey('style-neck'));
    await tester.ensureVisible(neckPicker);
    await tester.tap(neckPicker);
    await tester.pumpAndSettle();
    expect(find.byType(KandooraStyleThumbnail), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('style-neck-stand_collar')));
    await tester.pumpAndSettle();
    final painter = tester.widget<CustomPaint>(diagram).painter as KandooraDiagramPainter;
    expect(painter.style.selectionFor(KandooraStyleGroup.neck), KandooraStyleOption.standCollar);
    final tasselPicker = find.byKey(const ValueKey('style-tassel'));
    await tester.ensureVisible(tasselPicker);
    await tester.tap(tasselPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('style-tassel-none')));
    await tester.pumpAndSettle();
    for (final field in GarmentTemplate.kandoora().fields.where((f) => f.required)) {
      final input = find.descendant(
        of: find.byKey(ValueKey(field.id)), matching: find.byType(TextField),
      );
      expect(input, findsOneWidget, reason: field.id);
      await tester.ensureVisible(input);
      await tester.enterText(input, '20');
      await tester.pump();
    }
    final addService = find.text('Add service');
    await tester.ensureVisible(addService);
    await tester.tap(addService, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Basic stitching'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await tester.pumpAndSettle();
    final history = await repository.history('test-tenant', 'test-customer', 'kandoora');
    expect(history, hasLength(1));
    expect(history.first.values['chest'], 508000);
    expect(history.first.stitching.services.map((s) => s.id), ['basic']);
    expect(history.first.style.toValues(), {'neck': 'stand_collar', 'tassel': 'none'});
    await tester.ensureVisible(neckPicker);
    await tester.tap(neckPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('style-neck-round_slit')));
    await tester.pumpAndSettle();
    final reuse = find.byKey(const ValueKey('reuse-style'));
    await tester.ensureVisible(reuse);
    await tester.tap(reuse);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect((tester.widget<CustomPaint>(diagram).painter as KandooraDiagramPainter)
        .style.selectionFor(KandooraStyleGroup.neck), KandooraStyleOption.standCollar);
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
