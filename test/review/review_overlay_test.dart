import 'package:algo_tailor/features/review/review_comment.dart';
import 'package:algo_tailor/features/review/review_overlay.dart';
import 'package:algo_tailor/features/review/review_repository.dart';
import 'package:algo_tailor/features/review/screenshot.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeRepository implements ReviewRepository {
  final saved = <String, ReviewComment>{};
  bool fail = false;

  @override
  Future<void> save(ReviewComment comment) async {
    if (fail) throw Exception('offline');
    saved[comment.id] = comment;
  }

  @override
  Future<List<ReviewComment>> list() async => saved.values.toList();

  @override
  Future<void> setDone(String id, bool done) async {
    final c = saved[id]!;
    saved[id] = ReviewComment(
      id: c.id,
      text: c.text,
      reviewer: c.reviewer,
      createdAt: c.createdAt,
      widgetPath: c.widgetPath,
      visibleText: c.visibleText,
      platform: c.platform,
      screenSize: c.screenSize,
      done: done,
    );
  }
}

class SalesPage extends StatelessWidget {
  const SalesPage({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FilledButton(onPressed: onTap, child: const Text('Pay now')),
    ),
  );
}

void main() {
  late FakeRepository repository;
  late SharedPreferences prefs;
  final navigatorKey = GlobalKey<NavigatorState>();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repository = FakeRepository();
  });

  Future<void> pumpApp(
    WidgetTester tester,
    Widget home, {
    bool enabled = true,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        builder: reviewBuilder(
          enabled: enabled,
          navigatorKey: navigatorKey,
          repository: repository,
          prefs: prefs,
          capture: (_, __) async => null,
        ),
        home: home,
      ),
    );
  }

  Future<void> longPressAt(WidgetTester tester, Finder finder) async {
    await tester.longPressAt(tester.getCenter(finder));
    await tester.pumpAndSettle();
  }

  Future<void> startReview(WidgetTester tester) async {
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, String text) async {
    await tester.enterText(find.widgetWithText(TextField, 'Your name'), 'Sam');
    await tester.enterText(find.widgetWithText(TextField, 'Comment'), text);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows nothing when review mode is off', (tester) async {
    await pumpApp(tester, SalesPage(onTap: () {}), enabled: false);
    expect(find.text('Review'), findsNothing);
    expect(find.byType(ReviewOverlay), findsNothing);
  });

  testWidgets('saves a comment about the long-pressed widget', (tester) async {
    var taps = 0;
    await pumpApp(tester, SalesPage(onTap: () => taps++));
    await startReview(tester);

    await tester.tap(find.text('Pay now'), warnIfMissed: false);
    expect(taps, 0, reason: 'the app ignores touches while reviewing');

    await longPressAt(tester, find.text('Pay now'));
    await submit(tester, 'Too small');

    final comment = repository.saved.values.single;
    expect(comment.text, 'Too small');
    expect(comment.reviewer, 'Sam');
    expect(comment.widgetPath, contains('SalesPage > Scaffold'));
    expect(comment.widgetPath, endsWith('FilledButton > Text'));
    expect(comment.visibleText, 'Pay now');
    expect(prefs.getString('review_name'), 'Sam');
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('picks inside a dialog', (tester) async {
    await pumpApp(tester, SalesPage(onTap: () {}));
    showDialog<void>(
      context: navigatorKey.currentContext!,
      builder: (_) => const AlertDialog(content: Text('Delete item?')),
    );
    await tester.pumpAndSettle();
    await startReview(tester);
    await longPressAt(tester, find.text('Delete item?'));
    await submit(tester, 'Say which item');

    final comment = repository.saved.values.single;
    expect(comment.widgetPath, contains('AlertDialog'));
    expect(comment.visibleText, 'Delete item?');
  });

  testWidgets('ignores hidden tabs', (tester) async {
    await pumpApp(
      tester,
      const Scaffold(
        body: IndexedStack(
          children: [
            Center(child: Text('Visible tab')),
            Center(child: Text('Hidden tab')),
          ],
        ),
      ),
    );
    await startReview(tester);
    await longPressAt(tester, find.text('Visible tab'));
    await submit(tester, 'ok');

    expect(repository.saved.values.single.visibleText, 'Visible tab');
  });

  testWidgets('keeps the text when the save fails', (tester) async {
    repository.fail = true;
    await pumpApp(tester, SalesPage(onTap: () {}));
    await startReview(tester);
    await longPressAt(tester, find.text('Pay now'));
    await submit(tester, 'Keep me');

    expect(find.textContaining('Could not confirm'), findsOneWidget);
    expect(find.text('Keep me'), findsOneWidget);

    repository.fail = false;
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.saved.values.single.text, 'Keep me');
  });

  testWidgets('lists, marks done and copies as Markdown', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpApp(tester, SalesPage(onTap: () {}));
    await startReview(tester);
    await longPressAt(tester, find.text('Pay now'));
    await submit(tester, 'Too small');

    await tester.tap(find.text('Comments'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Copy as Markdown'));
    await tester.pumpAndSettle();

    expect(copied, startsWith('- [x] Too small\n  - Widget: `'));
  });

  testWidgets('captures a PNG of the app', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const SizedBox()));
    final bytes = await tester.runAsync(
      () => captureScreenshot(
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary,
        const Rect.fromLTWH(10, 10, 50, 50),
      ),
    );
    expect(bytes!.sublist(1, 4), 'PNG'.codeUnits);
  });
}
