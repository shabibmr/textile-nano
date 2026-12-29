import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class PickedWidget {
  const PickedWidget({
    required this.path,
    required this.visibleText,
    required this.rect,
  });

  final String path;
  final String visibleText;

  /// Relative to the root that was searched.
  final Rect rect;
}

/// Framework wrappers that say nothing about where a widget is.
const _noise = {
  'Align',
  'CupertinoTheme',
  'CustomPaint',
  'GestureDetector',
  'InkWell',
  'InheritedCupertinoTheme',
  'InheritedTheme',
  'Material',
  'Padding',
  'Theme',
  'Actions',
  'AnimatedBuilder',
  'AnimatedDefaultTextStyle',
  'AnimatedPhysicalModel',
  'AnimatedTheme',
  'Builder',
  'ColoredBox',
  'ConstrainedBox',
  'DecoratedBox',
  'DefaultSelectionStyle',
  'DefaultTextStyle',
  'Directionality',
  'Focus',
  'FocusScope',
  'FocusTraversalGroup',
  'IconTheme',
  'IgnorePointer',
  'KeyedSubtree',
  'Listener',
  'ListenableBuilder',
  'MediaQuery',
  'MouseRegion',
  'NotificationListener',
  'Offstage',
  'PhysicalModel',
  'PhysicalShape',
  'RawGestureDetector',
  'RepaintBoundary',
  'RichText',
  'Semantics',
  'TickerMode',
};

final _screenName = RegExp(r'(Page|Tab|Dialog|Shell|Editor|Form|Sheet)$');

/// Finds the innermost widget under [position], in the coordinates of [root].
PickedWidget? pickWidget(BuildContext root, Offset position) {
  final rootBox = root.findRenderObject()! as RenderBox;
  final result = BoxHitTestResult();
  rootBox.hitTest(result, position: position);

  RenderBox? target;
  for (final entry in result.path) {
    if (entry.target is RenderBox) {
      target = entry.target as RenderBox;
      break;
    }
  }
  if (target == null) return null;

  Element? element;
  void find(Element e) {
    if (element != null) return;
    if (e is RenderObjectElement && e.renderObject == target) {
      element = e;
      return;
    }
    e.visitChildren(find);
  }

  (root as Element).visitChildren(find);
  if (element == null) return null;

  final names = <String>[];
  var nearby = 0;
  bool add(Element e) {
    if (e == root) return false;
    final name = e.widget.runtimeType.toString().split('<').first;
    if (name.startsWith('_') || _noise.contains(name)) return true;
    // Keep the closest widgets, then only the screens that contain them.
    if (nearby < 10 || _screenName.hasMatch(name)) {
      names.add(name);
      nearby++;
    }
    return true;
  }

  add(element!);
  element!.visitAncestorElements(add);

  return PickedWidget(
    path: names.reversed.join(' > '),
    visibleText: _textNear(target, rootBox),
    rect: MatrixUtils.transformRect(
      target.getTransformTo(rootBox),
      Offset.zero & target.size,
    ),
  );
}

/// Text of [target], or of its closest ancestor that has any. Typed input is
/// left out.
String _textNear(RenderObject target, RenderObject root) {
  RenderObject? node = target;
  for (var i = 0; i < 5 && node != null && node != root; i++) {
    final parts = <String>[];
    void collect(RenderObject object) {
      if (object is RenderParagraph) {
        // Icons are drawn as private-use characters.
        final text = object.text
            .toPlainText()
            .replaceAll(
              RegExp('[\u{E000}-\u{F8FF}\u{F0000}-\u{10FFFF}]', unicode: true),
              '',
            )
            .trim();
        if (text.isNotEmpty) parts.add(text);
      }
      object.visitChildrenForSemantics(collect);
    }

    collect(node);
    if (parts.isNotEmpty) {
      final text = parts.join(' | ');
      return text.length > 200 ? '${text.substring(0, 200)}…' : text;
    }
    node = node.parent;
  }
  return '';
}
