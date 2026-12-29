import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:algo_tailor/features/tailoring/domain/stitching_service.dart';
import 'package:algo_tailor/features/tailoring/presentation/stitching_panel.dart';

void main() {
  testWidgets('Add service opens the menu and reports the choice', (
    tester,
  ) async {
    final added = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StitchingPanel(
            selection: const StitchingSelection(services: []),
            available: defaultStitchingServices,
            enabled: true,
            onAdd: (service) => added.add(service.id),
            onRemove: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Add service'), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Basic stitching'));
    await tester.pumpAndSettle();
    expect(added, ['basic']);
  });
}
