import 'dart:typed_data';

/// One reviewer comment about one widget.
class ReviewComment {
  const ReviewComment({
    required this.id,
    required this.text,
    required this.reviewer,
    required this.createdAt,
    required this.widgetPath,
    required this.visibleText,
    required this.platform,
    required this.screenSize,
    this.screenshot,
    this.done = false,
  });

  final String id;
  final String text;
  final String reviewer;
  final DateTime createdAt;

  /// Outermost first, e.g. `SalesPage > Card > Text`.
  final String widgetPath;
  final String visibleText;
  final String platform;
  final String screenSize;

  /// PNG with the widget outlined.
  final Uint8List? screenshot;
  final bool done;

  String toMarkdown() => [
    '- [${done ? 'x' : ' '}] ${text.replaceAll('\n', ' ')}',
    '  - Widget: `$widgetPath`',
    if (visibleText.isNotEmpty) '  - Shows: "$visibleText"',
    '  - $reviewer, ${createdAt.toIso8601String().substring(0, 10)}, '
        '$platform $screenSize',
  ].join('\n');
}
