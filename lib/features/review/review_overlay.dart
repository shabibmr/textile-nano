import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'review_comment.dart';
import 'review_comments_page.dart';
import 'review_repository.dart';
import 'screenshot.dart';
import 'widget_picker.dart';

/// Set with `--dart-define=REVIEW_MODE=true`.
const reviewModeEnabled = bool.fromEnvironment('REVIEW_MODE');

typedef Capture = Future<Uint8List?> Function(RenderRepaintBoundary, Rect);

/// For `MaterialApp.builder`. Null when review mode is off.
TransitionBuilder? reviewBuilder({
  required bool enabled,
  required GlobalKey<NavigatorState> navigatorKey,
  required ReviewRepository repository,
  required SharedPreferences prefs,
  Capture capture = captureScreenshot,
}) {
  if (!enabled) return null;
  return (context, child) => ReviewOverlay(
    navigatorKey: navigatorKey,
    repository: repository,
    prefs: prefs,
    capture: capture,
    child: child!,
  );
}

/// Adds a Review toggle above every screen and dialog. While it is on, the app
/// ignores touches and a long press comments on the widget under the finger.
class ReviewOverlay extends StatefulWidget {
  const ReviewOverlay({
    super.key,
    required this.navigatorKey,
    required this.repository,
    required this.prefs,
    required this.capture,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final ReviewRepository repository;
  final SharedPreferences prefs;
  final Capture capture;
  final Widget child;

  @override
  State<ReviewOverlay> createState() => _ReviewOverlayState();
}

class _ReviewOverlayState extends State<ReviewOverlay> {
  final _appKey = GlobalKey();
  bool _reviewing = false;

  /// True while our own dialog or page is open, so that it can be used.
  bool _busy = false;
  Rect? _highlight;
  Offset _buttons = const Offset(8, 120);

  Future<void> _comment(Offset position) async {
    final root = _appKey.currentContext!;
    final picked = pickWidget(root, position);
    if (picked == null) return;
    final size = MediaQuery.sizeOf(context);
    setState(() {
      _busy = true;
      _highlight = picked.rect;
    });
    final screenshot = await widget.capture(
      root.findRenderObject()! as RenderRepaintBoundary,
      picked.rect,
    );
    final dialogContext = widget.navigatorKey.currentContext;
    if (dialogContext != null && dialogContext.mounted) {
      final id = const Uuid().v4();
      final createdAt = DateTime.now();
      await showDialog<void>(
        context: dialogContext,
        barrierDismissible: false,
        builder: (_) => _CommentDialog(
          path: picked.path,
          reviewer: widget.prefs.getString('review_name') ?? '',
          onSave: (text, reviewer) async {
            await widget.prefs.setString('review_name', reviewer);
            await widget.repository.save(
              ReviewComment(
                id: id,
                text: text,
                reviewer: reviewer,
                createdAt: createdAt,
                widgetPath: picked.path,
                visibleText: picked.visibleText,
                platform:
                    '${kIsWeb ? 'web ' : ''}${defaultTargetPlatform.name}',
                screenSize: '${size.width.round()}x${size.height.round()}',
                screenshot: screenshot,
              ),
            );
          },
        ),
      );
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _highlight = null;
      });
    }
  }

  Future<void> _openList() async {
    setState(() => _busy = true);
    await widget.navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ReviewCommentsPage(repository: widget.repository),
      ),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        RepaintBoundary(key: _appKey, child: widget.child),
        if (_reviewing && !_busy)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPressStart: (d) => _comment(d.localPosition),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: colors.error, width: 2),
                ),
              ),
            ),
          ),
        if (_highlight != null)
          Positioned.fromRect(
            rect: _highlight!,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: colors.error, width: 2),
                  color: colors.error.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
        if (!_busy)
          Positioned(
            right: _buttons.dx,
            bottom: _buttons.dy,
            child: GestureDetector(
              // Draggable, so it never hides what needs a comment.
              onPanUpdate: (d) => setState(() => _buttons -= d.delta),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(24),
                color: _reviewing ? colors.errorContainer : colors.surface,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: () => setState(() => _reviewing = !_reviewing),
                      icon: Icon(_reviewing ? Icons.close : Icons.rate_review),
                      label: Text(_reviewing ? 'Stop review' : 'Review'),
                    ),
                    if (_reviewing)
                      TextButton(
                        onPressed: _openList,
                        child: const Text('Comments'),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CommentDialog extends StatefulWidget {
  const _CommentDialog({
    required this.path,
    required this.reviewer,
    required this.onSave,
  });

  final String path;
  final String reviewer;
  final Future<void> Function(String text, String reviewer) onSave;

  @override
  State<_CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends State<_CommentDialog> {
  late final _name = TextEditingController(text: widget.reviewer);
  final _text = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final text = _text.text.trim();
    if (name.isEmpty || text.isEmpty) {
      setState(() => _error = 'Enter your name and a comment.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(text, name);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not confirm the save: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Review comment'),
      scrollable: true,
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.path, style: Theme.of(context).textTheme.bodySmall),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Your name'),
            ),
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              decoration: const InputDecoration(labelText: 'Comment'),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save'),
        ),
      ],
    );
  }
}
