import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawShapeDecoration;

import '../theme.dart';
import 'style_slots.dart';

/// Fixed sizes of borders, bars and boxes.
abstract final class CivicMetrics {
  /// The border of a field.
  static const double edge = 2;

  /// How much wider the border gets with the focus.
  static const double focusEdgeGrowth = 2;

  /// The width of the focus ring of a field.
  static const double focusRing = 4;

  /// The height of the bar under something with the focus, and of a button's edge.
  static const double bar = 4;

  /// The height of buttons and fields.
  static const double controlHeight = 48;

  /// The size of a checkbox and a radio button.
  static const double box = 24;

  /// The width of the line beside a warning or an error.
  static const double insetRule = 4;

  /// The border of menus, dialogs and open lists.
  static const double hairline = 1;
}

/// The width of a field's border in [t].
double civicFieldEdge(CivicThemeData t) =>
    t.fieldSide?.width ?? CivicMetrics.edge;

/// The colour of a field's border in [t].
Color civicFieldEdgeColor(CivicThemeData t) => t.fieldSide?.color ?? t.border;

/// [fill] changed a little while hovered or pressed.
Color civicPointerFill(Color fill, Color ink, Set<WidgetState> states) {
  if (states.contains(WidgetState.disabled)) return fill;
  final double opacity;
  if (states.contains(WidgetState.pressed)) {
    opacity = 0.12;
  } else if (states.contains(WidgetState.hovered)) {
    opacity = 0.08;
  } else {
    return fill;
  }
  return Color.alphaBlend(ink.withValues(alpha: ink.a * opacity), fill);
}

/// The background, border and shadow of menus, dialogs and open lists.
ShapeDecoration civicFloating({
  required Color color,
  required Color hairline,
  required bool dark,
  required OutlinedBorder shape,
  List<BoxShadow>? shadows,
  BorderSide? side,
  bool atBottom = false,
}) {
  final outline = shape.copyWith(
    side: side ?? BorderSide(color: hairline, width: CivicMetrics.hairline),
  );
  final cast =
      shadows ??
      [
        BoxShadow(
          color: Color(dark ? 0x99000000 : 0x2E0C1116),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];
  return atBottom
      ? _AtBottom(color: color, shape: outline, shadows: cast)
      : RawShapeDecoration(color: color, shape: outline, shadows: cast);
}

// A panel on the screen's bottom, painted on past it: its line and its corners
// there are out of sight.
class _AtBottom extends RawShapeDecoration {
  const _AtBottom({super.color, super.shadows, required super.shape});

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _AtBottomPainter(super.createBoxPainter(onChanged));
}

class _AtBottomPainter extends BoxPainter {
  _AtBottomPainter(this._panel);

  final BoxPainter _panel;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final box = configuration.size!;
    _panel.paint(
      canvas,
      offset,
      configuration.copyWith(size: Size(box.width, box.height + 48)),
    );
  }

  @override
  void dispose() {
    _panel.dispose();
    super.dispose();
  }
}

/// [child] with [shadows] in [shape].
Widget civicCast(List<BoxShadow>? shadows, ShapeBorder shape, Widget child) =>
    shadows == null || shadows.isEmpty
    ? child
    : DecoratedBox(
        decoration: RawShapeDecoration(
          shape: shape is OutlinedBorder
              ? shape.copyWith(side: BorderSide.none)
              : shape,
          shadows: shadows,
        ),
        child: child,
      );

/// Paints the surface of a button, with its edge and its focus.
class CivicSurfacePainter extends CustomPainter {
  /// A surface.
  CivicSurfacePainter({
    required this.fill,
    required this.edgeColor,
    required this.edgeHeight,
    required this.press,
    required this.focus,
    required this.focusColor,
    required this.barColor,
    this.side,
    this.outset = 0,
    this.shape,
    this.textDirection,
  });

  /// The colour.
  final Color fill;

  /// The colour of the edge at the bottom.
  final Color edgeColor;

  /// The height of the edge at the bottom; 0 for none.
  final double edgeHeight;

  /// How far it is pressed, from 0 to 1.
  final double press;

  /// How far the focus has appeared, from 0 to 1.
  final double focus;

  /// The background with the focus.
  final Color focusColor;

  /// The bar at the bottom with the focus.
  final Color barColor;

  /// The border.
  final BorderSide? side;

  /// How much wider it is painted at each side, for a link.
  final double outset;

  /// The shape; square when null.
  final OutlinedBorder? shape;

  /// The reading direction, for the corners of [shape].
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final sink = edgeHeight * press;
    final faceHeight = size.height - edgeHeight;
    final face = Rect.fromLTWH(
      -outset,
      sink,
      size.width + 2 * outset,
      faceHeight,
    );
    final outline = shape;
    if (outline != null) {
      canvas
        ..save()
        ..clipPath(
          outline.getOuterPath(
            Rect.fromLTRB(face.left, sink, face.right, size.height),
            textDirection: textDirection,
          ),
        );
    }
    _paint(canvas, size, face);
    if (outline != null) canvas.restore();
  }

  void _paint(Canvas canvas, Size size, Rect face) {
    final sink = edgeHeight * press;
    final f = focus.clamp(0.0, 1.0);
    final fillColor = Color.lerp(fill, focusColor, f)!;
    if (fillColor.a > 0) canvas.drawRect(face, Paint()..color = fillColor);
    final s = side;
    if (s != null && s.width > 0 && f < 1) {
      final faded = s.copyWith(
        color: s.color.withValues(alpha: s.color.a * (1 - f)),
      );
      final outline = shape;
      if (outline != null) {
        // The edge runs round the face's own corners.
        outline
            .copyWith(side: faded)
            .paint(canvas, face, textDirection: textDirection);
      } else {
        canvas.drawRect(
          face.deflate(s.width / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.width
            ..color = faded.color,
        );
      }
    }
    // The solid edge, what is left of it under a press.
    final edgeLeft = edgeHeight - sink;
    if (edgeLeft > 0) {
      canvas.drawRect(
        Rect.fromLTWH(face.left, face.bottom, face.width, edgeLeft),
        Paint()..color = Color.lerp(edgeColor, barColor, f)!,
      );
    }
    // A face with no edge of its own takes the bar on focus, inside its box.
    if (f > 0 && edgeHeight == 0) {
      canvas.drawRect(
        Rect.fromLTWH(
          face.left,
          size.height - CivicMetrics.bar,
          face.width,
          CivicMetrics.bar,
        ),
        Paint()..color = barColor.withValues(alpha: barColor.a * f),
      );
    }
  }

  @override
  bool shouldRepaint(CivicSurfacePainter old) =>
      old.fill != fill ||
      old.edgeColor != edgeColor ||
      old.edgeHeight != edgeHeight ||
      old.press != press ||
      old.focus != focus ||
      old.focusColor != focusColor ||
      old.barColor != barColor ||
      old.outset != outset ||
      old.shape != shape ||
      old.textDirection != textDirection ||
      old.side != side;
}

/// Paints the box of a field, with its border and its focus.
class CivicWellPainter extends CustomPainter {
  /// A box.
  CivicWellPainter({
    required this.fill,
    required this.edgeColor,
    required this.focus,
    required this.focusColor,
    required this.focusEdgeColor,
    this.edge = CivicMetrics.edge,
    this.stateSide,
    this.circle = false,
    this.shape,
    this.textDirection,
  });

  /// The colour.
  final Color fill;

  /// The border for an error or for something disabled.
  final BorderSide? stateSide;

  /// The colour of the border.
  final Color edgeColor;

  /// The width of the border.
  final double edge;

  /// How far the focus has appeared, from 0 to 1.
  final double focus;

  /// The colour of the focus ring.
  final Color focusColor;

  /// The colour of the border with the focus.
  final Color focusEdgeColor;

  /// Whether it is round, as a radio button.
  final bool circle;

  /// The shape; square when null.
  final ShapeBorder? shape;

  /// The reading direction, for the corners of [shape].
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Offset.zero & size;
    final f = focus.clamp(0.0, 1.0);
    final fillPaint = Paint()..color = fill;
    final grow = CivicMetrics.focusEdgeGrowth * f;
    final width = stateSide?.width ?? (edge + grow);
    final showEdge = stateSide?.style != BorderStyle.none;
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = stateSide?.color ?? Color.lerp(edgeColor, focusEdgeColor, f)!;
    final ringWidth = CivicMetrics.focusRing * f;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth
      ..color = focusColor.withValues(alpha: focusColor.a * math.min(1, f * 2));
    if (circle) {
      final c = outer.center;
      final r = outer.shortestSide / 2;
      canvas.drawCircle(c, r, fillPaint);
      if (showEdge) canvas.drawCircle(c, r - width / 2, edgePaint);
      if (ringWidth > 0) canvas.drawCircle(c, r + ringWidth / 2, ringPaint);
    } else if (shape case final outline?) {
      final bare = outline is OutlinedBorder
          ? outline.copyWith(side: BorderSide.none)
          : outline;
      Path at(Rect r) => bare.getOuterPath(r, textDirection: textDirection);
      canvas.drawPath(at(outer), fillPaint);
      if (showEdge) canvas.drawPath(at(outer.deflate(width / 2)), edgePaint);
      if (ringWidth > 0) {
        final by = ringWidth / 2;
        canvas.drawPath(
          civicOutset(
            outline,
            by,
          ).getOuterPath(outer.inflate(by), textDirection: textDirection),
          ringPaint,
        );
      }
    } else {
      canvas.drawRect(outer, fillPaint);
      if (showEdge) canvas.drawRect(outer.deflate(width / 2), edgePaint);
      if (ringWidth > 0) {
        canvas.drawRect(outer.inflate(ringWidth / 2), ringPaint);
      }
    }
  }

  @override
  bool shouldRepaint(CivicWellPainter old) =>
      old.fill != fill ||
      old.edgeColor != edgeColor ||
      old.edge != edge ||
      old.stateSide != stateSide ||
      old.focus != focus ||
      old.focusColor != focusColor ||
      old.focusEdgeColor != focusEdgeColor ||
      old.circle != circle ||
      old.shape != shape ||
      old.textDirection != textDirection;
}

/// The colour that a hovered or pressed row is mixed with.
Color civicRowWash(CivicThemeData t) => t.isDark ? t.floatingEdge : t.rule;
