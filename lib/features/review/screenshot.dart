import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

/// PNG of [boundary], at most 640px on its long side, with [highlight]
/// outlined. Null when it cannot be captured or is too large to store.
Future<Uint8List?> captureScreenshot(
  RenderRepaintBoundary boundary,
  Rect highlight,
) async {
  try {
    final scale = min(1.0, 640 / boundary.size.longestSide);
    final image = await boundary.toImage(pixelRatio: scale);
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawImage(image, Offset.zero, Paint())
      ..drawRect(
        Rect.fromLTRB(
          highlight.left * scale,
          highlight.top * scale,
          highlight.right * scale,
          highlight.bottom * scale,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFFE53935),
      );
    final marked = await recorder.endRecording().toImage(
      image.width,
      image.height,
    );
    final data = await marked.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    marked.dispose();
    final bytes = data?.buffer.asUint8List();
    // A Firestore document holds at most 1 MiB.
    return bytes == null || bytes.length > 900 * 1024 ? null : bytes;
  } catch (_) {
    return null;
  }
}
