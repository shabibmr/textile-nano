import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../domain/measurements.dart';
import '../domain/kandoora_style.dart';

/// These coordinates are in a fixed 1040 × 550 canvas. The text inputs and
/// dimension guides use that same coordinate system; no values are baked in.
class DiagramAnchor {
  const DiagramAnchor(this.input, this.start, this.end, {this.ring = false});
  final Offset input;
  final Offset start;
  final Offset end;
  final bool ring;
}

const kandooraAnchors = <String, DiagramAnchor>{
  'length': DiagramAnchor(Offset(8, 245), Offset(132, 78), Offset(132, 510)),
  'neck': DiagramAnchor(
    Offset(328, 7),
    Offset(244, 68),
    Offset(306, 68),
    ring: true,
  ),
  'chest': DiagramAnchor(
    Offset(217, 160),
    Offset(191, 205),
    Offset(359, 205),
    ring: true,
  ),
  'waist': DiagramAnchor(
    Offset(217, 242),
    Offset(183, 286),
    Offset(367, 286),
    ring: true,
  ),
  'hip': DiagramAnchor(
    Offset(217, 324),
    Offset(175, 368),
    Offset(375, 368),
    ring: true,
  ),
  'sleeve': DiagramAnchor(Offset(414, 167), Offset(356, 89), Offset(413, 281)),
  'cuff': DiagramAnchor(
    Offset(414, 295),
    Offset(374, 289),
    Offset(419, 302),
    ring: true,
  ),
  'hem': DiagramAnchor(
    Offset(217, 454),
    Offset(153, 507),
    Offset(397, 507),
    ring: true,
  ),
  'shoulder': DiagramAnchor(Offset(704, 7), Offset(655, 91), Offset(825, 91)),
  'armhole': DiagramAnchor(
    Offset(565, 165),
    Offset(651, 118),
    Offset(650, 187),
    ring: true,
  ),
  'backLength': DiagramAnchor(
    Offset(757, 260),
    Offset(740, 69),
    Offset(740, 510),
  ),
};

class KandooraDiagramPainter extends CustomPainter {
  const KandooraDiagramPainter({
    required this.fields,
    required this.active,
    required this.outline,
    required this.fabric,
    required this.highlight,
    this.style = const KandooraStyle.empty(),
    this.styleLabels = const {},
  });

  final List<MeasurementField> fields;
  final String? active;
  final Color outline;
  final Color fabric;
  final Color highlight;
  final KandooraStyle style;

  /// Group id to the label of a shop-added option. Built-in styles redraw the
  /// garment; a custom style is named on the front because it has no drawing.
  final Map<String, String> styleLabels;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1040, size.height / 550);
    _garment(canvas, 275, false);
    _garment(canvas, 740, true);
    for (final field in fields) {
      final anchor = kandooraAnchors[field.id];
      if (anchor == null) continue;
      final paint = Paint()
        ..color = field.id == active
            ? highlight
            : outline.withValues(alpha: .65)
        ..strokeWidth = field.id == active ? 2.5 : 1.35
        ..style = PaintingStyle.stroke;
      if (anchor.ring) {
        if (field.id == 'armhole') {
          final curve = Path()
            ..moveTo(anchor.start.dx, anchor.start.dy)
            ..quadraticBezierTo(
              anchor.start.dx + 17,
              151,
              anchor.end.dx,
              anchor.end.dy,
            );
          _dashed(canvas, curve, paint);
        } else {
          final rect = Rect.fromPoints(
            anchor.start.translate(0, -8),
            anchor.end.translate(0, 8),
          );
          final ellipse = Path()..addOval(rect);
          _dashed(canvas, ellipse, paint);
        }
      } else {
        canvas.drawLine(anchor.start, anchor.end, paint);
        _arrow(canvas, anchor.start, anchor.end, paint);
        _arrow(canvas, anchor.end, anchor.start, paint);
      }
      final label = anchor.input.translate(55, 29);
      final target = Offset.lerp(anchor.start, anchor.end, .5)!;
      canvas.drawLine(label, target, paint);
    }
    canvas.restore();
  }

  void _garment(Canvas canvas, double x, bool back) {
    canvas.save();
    canvas.translate(x, 0);
    // Full-length Emirati-style collarless robe with cuffed long sleeves.
    final path = Path()
      ..moveTo(-31, 57)
      ..quadraticBezierTo(0, 69, 31, 57)
      ..lineTo(84, 82)
      ..quadraticBezierTo(105, 93, 113, 120)
      ..lineTo(145, 290)
      ..lineTo(99, 301)
      ..lineTo(72, 185)
      ..quadraticBezierTo(82, 336, 122, 508)
      ..quadraticBezierTo(0, 521, -122, 508)
      ..quadraticBezierTo(-82, 336, -72, 185)
      ..lineTo(-99, 301)
      ..lineTo(-145, 290)
      ..lineTo(-113, 120)
      ..quadraticBezierTo(-105, 93, -84, 82)
      ..close();
    canvas.drawShadow(path, Colors.black26, 2, false);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [
            fabric,
            Color.lerp(fabric, const Color(0xffd5dfe0), .45)!,
            fabric,
          ],
          stops: const [0, .55, 1],
        ).createShader(const Rect.fromLTWH(-145, 55, 290, 465)),
    );
    final seam = Paint()
      ..color = outline
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, seam);
    final sleeve = style.selectionFor(KandooraStyleGroup.sleeve);
    final neck = style.selectionFor(KandooraStyleGroup.neck);
    final pocket = style.selectionFor(KandooraStyleGroup.pocket);
    final tassel = style.selectionFor(KandooraStyleGroup.tassel);
    // The style layers alter the garment preview only; measurement guide
    // anchors retain the same coordinates and values.
    if (sleeve != KandooraStyleOption.openSleeve) {
      final y = sleeve == KandooraStyleOption.buttonCuff ? 269.0 : 278.0;
      canvas.drawLine(Offset(-139, y), Offset(-101, y + 10), seam);
      canvas.drawLine(Offset(139, y), Offset(101, y + 10), seam);
    } else {
      canvas.drawLine(const Offset(-143, 288), const Offset(-99, 299), seam);
      canvas.drawLine(const Offset(143, 288), const Offset(99, 299), seam);
    }
    if (sleeve == KandooraStyleOption.buttonCuff) {
      canvas.drawCircle(const Offset(-122, 286), 3, seam);
      canvas.drawCircle(const Offset(122, 286), 3, seam);
    }
    canvas.drawPath(
      Path()
        ..moveTo(-31, 57)
        ..quadraticBezierTo(0, 82, 31, 57),
      seam,
    );
    if (neck == KandooraStyleOption.standCollar) {
      final collar = Path()
        ..moveTo(-31, 57)
        ..lineTo(-31, 45)
        ..quadraticBezierTo(0, 57, 31, 45)
        ..lineTo(31, 57);
      canvas.drawPath(collar, Paint()..color = fabric);
      canvas.drawPath(collar, seam);
    }
    final soft = Paint()
      ..color = outline.withValues(alpha: .22)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final fold in [-48.0, -20.0, 29.0, 56.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(fold * .6, 221)
          ..quadraticBezierTo(fold, 355, fold * 1.4, 501),
        soft,
      );
    }
    if (!back) {
      _customNote(canvas, 'neck', const Offset(36, 40));
      _customNote(canvas, 'sleeve', const Offset(78, 230));
      _customNote(canvas, 'pocket', const Offset(-118, 250));
      _customNote(canvas, 'tassel', const Offset(16, 96));
      canvas.drawLine(const Offset(0, 71), const Offset(0, 125), seam);
      if (neck == KandooraStyleOption.roundButtons) {
        for (final y in [84.0, 97.0, 110.0]) {
          canvas.drawCircle(Offset(4, y), 2.3, seam);
        }
      }
      if (pocket == KandooraStyleOption.chestPocket ||
          pocket == KandooraStyleOption.bothPockets) {
        canvas.drawPath(
          Path()
            ..moveTo(27, 133)
            ..lineTo(62, 133)
            ..lineTo(61, 164)
            ..lineTo(44, 174)
            ..lineTo(28, 164)
            ..close(),
          seam,
        );
      }
      if (pocket == KandooraStyleOption.sidePocket ||
          pocket == KandooraStyleOption.bothPockets) {
        canvas.drawLine(const Offset(-84, 303), const Offset(-78, 344), seam);
        canvas.drawLine(const Offset(84, 303), const Offset(78, 344), seam);
      }
      if (tassel == KandooraStyleOption.removableTassel ||
          tassel == KandooraStyleOption.fixedTassel) {
        if (tassel == KandooraStyleOption.removableTassel) {
          canvas.drawCircle(const Offset(0, 82), 4, seam);
        }
        canvas.drawPath(
          Path()
            ..moveTo(0, 88)
            ..quadraticBezierTo(10, 115, 8, 145),
          seam,
        );
        canvas.drawPath(
          Path()
            ..moveTo(8, 143)
            ..lineTo(4, 157)
            ..lineTo(12, 157)
            ..close(),
          seam,
        );
      }
    }
    canvas.restore();
  }

  void _customNote(Canvas canvas, String groupId, Offset at) {
    final id = style.extras[groupId];
    if (id == null) return;
    final painter = TextPainter(
      text: TextSpan(
        text: styleLabels[groupId] ?? id,
        style: TextStyle(
          color: outline,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 110);
    painter.paint(canvas, at);
  }

  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      for (var p = 0.0; p < metric.length; p += 8) {
        canvas.drawPath(
          metric.extractPath(p, math.min(p + 5, metric.length)),
          paint,
        );
      }
    }
  }

  void _arrow(Canvas canvas, Offset tip, Offset other, Paint paint) {
    final angle = (other - tip).direction;
    for (final spread in [-.45, .45]) {
      final end = tip + Offset.fromDirection(angle + spread, 8);
      canvas.drawLine(tip, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant KandooraDiagramPainter oldDelegate) =>
      active != oldDelegate.active ||
      fields != oldDelegate.fields ||
      outline != oldDelegate.outline ||
      fabric != oldDelegate.fabric ||
      highlight != oldDelegate.highlight ||
      !style.sameAs(oldDelegate.style) ||
      styleLabels.length != oldDelegate.styleLabels.length ||
      styleLabels.entries.any(
        (entry) => oldDelegate.styleLabels[entry.key] != entry.value,
      );
}
