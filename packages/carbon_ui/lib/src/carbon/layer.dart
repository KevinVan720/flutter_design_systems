/// The base that components are drawn on: a background with lines, and the layers that set its colour.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A side of a box.
///
/// {@category Theme}
enum CarbonSide {
  /// The top.
  top,

  /// The bottom.
  bottom,

  /// The side where text starts: the left in a left-to-right language.
  start,

  /// The side where text ends.
  end,
}

/// A line along one side of a box, for a [CarbonDecoration].
///
/// ```dart
/// const CarbonLine(side: CarbonSide.bottom, color: Color(0xFF8A8A8A))
/// ```
///
/// {@category Theme}
@immutable
class CarbonLine {
  /// A line along [side].
  const CarbonLine({
    required this.side,
    required this.color,
    this.width = 1,
    this.inset = 0,
    this.offset = 0,
  });

  /// The side it is on.
  final CarbonSide side;

  /// Its colour.
  final Color color;

  /// Its thickness.
  final double width;

  /// How much shorter it is at each end.
  final double inset;

  /// How far inside the box it is.
  final double offset;

  /// Between [a] and [b] at [t]. A line on another side changes at once, halfway.
  static CarbonLine lerp(CarbonLine a, CarbonLine b, double t) => CarbonLine(
    side: t < 0.5 ? a.side : b.side,
    color: Color.lerp(a.color, b.color, t)!,
    width: lerpDouble(a.width, b.width, t)!,
    inset: lerpDouble(a.inset, b.inset, t)!,
    offset: lerpDouble(a.offset, b.offset, t)!,
  );

  /// Where the line is in [rect].
  Rect rectIn(Rect rect, TextDirection direction) {
    final rtl = direction == TextDirection.rtl;
    final s = switch (side) {
      CarbonSide.start => rtl ? AxisDirection.right : AxisDirection.left,
      CarbonSide.end => rtl ? AxisDirection.left : AxisDirection.right,
      CarbonSide.top => AxisDirection.up,
      CarbonSide.bottom => AxisDirection.down,
    };
    return switch (s) {
      AxisDirection.up => Rect.fromLTWH(
        rect.left + inset,
        rect.top + offset,
        rect.width - inset * 2,
        width,
      ),
      AxisDirection.down => Rect.fromLTWH(
        rect.left + inset,
        rect.bottom - offset - width,
        rect.width - inset * 2,
        width,
      ),
      AxisDirection.left => Rect.fromLTWH(
        rect.left + offset,
        rect.top + inset,
        width,
        rect.height - inset * 2,
      ),
      AxisDirection.right => Rect.fromLTWH(
        rect.right - offset - width,
        rect.top + inset,
        width,
        rect.height - inset * 2,
      ),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is CarbonLine &&
      other.side == side &&
      other.color == color &&
      other.width == width &&
      other.inset == inset &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(side, color, width, inset, offset);
}

/// A background with a border, lines along its sides and shadows, for widgets of your own. A [CarbonFrame] draws it.
///
/// ```dart
/// CarbonDecoration(fill: colors.layer01, rules: [CarbonLine(side: CarbonSide.bottom, color: colors.borderStrong01)])
/// ```
///
/// {@category Theme}
@immutable
class CarbonDecoration {
  /// A decoration; without values it draws nothing.
  const CarbonDecoration({
    this.fill,
    this.edge,
    this.stroke = 1,
    this.overlayColor,
    this.rules = const [],
    this.round = false,
    this.radii = BorderRadiusDirectional.zero,
    this.shape,
    this.shadows,
  });

  /// The background colour; null for none.
  final Color? fill;

  /// The colour of the border; null for none.
  final Color? edge;

  /// The width of the border.
  final double stroke;

  /// A colour over [fill], such as for hover.
  final Color? overlayColor;

  /// Lines along the sides, over the background.
  final List<CarbonLine> rules;

  /// Whether it is a circle, or a pill when it isn't square.
  final bool round;

  /// The radius of each corner.
  final BorderRadiusGeometry radii;

  /// The shape; null uses a box with [radii], or [round].
  final ShapeBorder? shape;

  /// The shadows below it.
  final List<BoxShadow>? shadows;

  /// A copy with the given values replaced.
  CarbonDecoration copyWith({
    Color? fill,
    Color? edge,
    double? stroke,
    Color? overlayColor,
    List<CarbonLine>? rules,
    bool? round,
    BorderRadiusGeometry? radii,
    ShapeBorder? shape,
    List<BoxShadow>? shadows,
  }) => CarbonDecoration(
    fill: fill ?? this.fill,
    edge: edge ?? this.edge,
    stroke: stroke ?? this.stroke,
    overlayColor: overlayColor ?? this.overlayColor,
    rules: rules ?? this.rules,
    round: round ?? this.round,
    radii: radii ?? this.radii,
    shape: shape ?? this.shape,
    shadows: shadows ?? this.shadows,
  );

  /// Between [a] and [b] at [t]. A colour or line that only one of them has fades.
  static CarbonDecoration lerp(
    CarbonDecoration a,
    CarbonDecoration b,
    double t,
  ) {
    if (identical(a, b) || t >= 1) return b;
    if (t <= 0) return a;
    Color? c(Color? x, Color? y) => x == null && y == null
        ? null
        : Color.lerp(
            x ?? y!.withValues(alpha: 0),
            y ?? x!.withValues(alpha: 0),
            t,
          );
    final rules = <CarbonLine>[];
    for (final r in b.rules) {
      final from = a.rules.where((x) => x.side == r.side).firstOrNull;
      rules.add(
        from == null
            ? CarbonLine(
                side: r.side,
                color: r.color.withValues(alpha: r.color.a * t),
                width: r.width,
                inset: r.inset,
                offset: r.offset,
              )
            : CarbonLine.lerp(from, r, t),
      );
    }
    for (final r in a.rules) {
      if (b.rules.any((x) => x.side == r.side)) continue;
      rules.add(
        CarbonLine(
          side: r.side,
          color: r.color.withValues(alpha: r.color.a * (1 - t)),
          width: r.width,
          inset: r.inset,
          offset: r.offset,
        ),
      );
    }
    return CarbonDecoration(
      fill: c(a.fill, b.fill),
      edge: c(a.edge, b.edge),
      stroke: lerpDouble(a.stroke, b.stroke, t)!,
      overlayColor: c(a.overlayColor, b.overlayColor),
      rules: rules,
      round: t < 0.5 ? a.round : b.round,
      radii: BorderRadiusGeometry.lerp(a.radii, b.radii, t) ?? b.radii,
      shape: a.shape == null || b.shape == null
          ? (t < 0.5 ? a.shape : b.shape)
          : ShapeBorder.lerp(a.shape, b.shape, t),
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CarbonDecoration &&
      other.fill == fill &&
      other.edge == edge &&
      other.stroke == stroke &&
      other.overlayColor == overlayColor &&
      listEquals(other.rules, rules) &&
      other.round == round &&
      other.radii == radii &&
      other.shape == shape &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    fill,
    edge,
    stroke,
    overlayColor,
    Object.hashAll(rules),
    round,
    radii,
    shape,
    shadows == null ? null : Object.hashAll(shadows!),
  );
}

/// The outline of [decoration] in [rect].
///
/// {@category Theme}
Path carbonDecorationOutline(
  CarbonDecoration decoration,
  Rect rect,
  TextDirection direction,
) {
  final shape = decoration.shape;
  if (shape != null) return shape.getOuterPath(rect, textDirection: direction);
  if (decoration.round) {
    return Path()..addRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide / 2)),
    );
  }
  final radii = decoration.radii.resolve(direction);
  return radii == BorderRadius.zero
      ? (Path()..addRect(rect))
      : (Path()..addRRect(radii.toRRect(rect)));
}

/// The outline of [decoration] in [rect], made larger by [by] on every side, or smaller when that is negative. Its
/// corners stay concentric.
///
/// {@category Theme}
Path carbonOutlineOutside(
  CarbonDecoration decoration,
  Rect rect,
  double by,
  TextDirection direction,
) {
  final shape = decoration.shape;
  if (shape != null) {
    final corners = RawCornerBorder.maybeFrom(shape);
    return (corners?.outset(EdgeInsets.all(by)) ?? shape).getOuterPath(
      rect.inflate(by),
      textDirection: direction,
    );
  }
  final radii = decoration.radii.resolve(direction);
  return decoration.round || radii == BorderRadius.zero
      ? carbonDecorationOutline(decoration, rect.inflate(by), direction)
      : (Path()
          ..addRRect(RawCornerBorder.outsetRRect(radii.toRRect(rect), by)));
}

/// Paints a [CarbonDecoration].
///
/// {@category Theme}
class CarbonDecorationPainter extends CustomPainter {
  /// A painter for [decoration].
  const CarbonDecorationPainter({
    required this.decoration,
    required this.textDirection,
  });

  /// What it paints.
  final CarbonDecoration decoration;

  /// The reading direction, for lines and corners at the start and end.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final outline = carbonDecorationOutline(decoration, rect, textDirection);
    for (final s in decoration.shadows ?? const <BoxShadow>[]) {
      // A shadow's spread grows the outline it is cast from: without it a
      // ring cast as a spread (a colour's thumb) lay hidden under its part.
      final by = s.spreadRadius, box = rect.inflate(by);
      final shape = decoration.shape;
      final radii = decoration.radii.resolve(textDirection);
      paintBoxShadow(
        canvas,
        shape != null || radii == BorderRadius.zero && !decoration.round
            ? RRect.fromRectXY(box, 0, 0)
            : decoration.round
            ? RRect.fromRectAndRadius(
                box,
                Radius.circular(box.shortestSide / 2),
              )
            : RawCornerBorder.outsetRRect(radii.toRRect(rect), by),
        s,
        shape: by == 0 || shape == null
            ? shape
            : RawCornerBorder.maybeFrom(shape)?.outset(EdgeInsets.all(by)) ??
                  shape,
        textDirection: textDirection,
      );
    }
    final fill = decoration.fill;
    if (fill != null && fill.a > 0) {
      canvas.drawPath(outline, Paint()..color = fill);
    }
    final wash = decoration.overlayColor;
    if (wash != null && wash.a > 0) {
      canvas.drawPath(outline, Paint()..color = wash);
    }
    final edge = decoration.edge;
    if (edge != null && edge.a > 0 && decoration.stroke > 0) {
      final w = decoration.stroke;
      final inner = carbonDecorationOutline(
        decoration,
        rect.deflate(w / 2),
        textDirection,
      );
      canvas.drawPath(
        inner,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = w,
      );
    }
    if (decoration.rules.isEmpty) return;
    canvas.save();
    canvas.clipPath(outline);
    for (final r in decoration.rules) {
      if (r.color.a <= 0 || r.width <= 0) continue;
      canvas.drawRect(r.rectIn(rect, textDirection), Paint()..color = r.color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CarbonDecorationPainter old) =>
      old.decoration != decoration || old.textDirection != textDirection;
}

/// Draws a [CarbonDecoration] behind [child], and animates when it changes.
///
/// ```dart
/// CarbonFrame(decoration: CarbonDecoration(fill: colors.layer01), child: Padding(padding: const EdgeInsets.all(16), child: content))
/// ```
///
/// {@category Lists and data}
class CarbonFrame extends StatefulWidget {
  /// A frame around [child].
  const CarbonFrame({
    super.key,
    required this.decoration,
    this.child,
    this.spring,
  });

  /// What it draws.
  final CarbonDecoration decoration;

  /// What is inside.
  final Widget? child;

  /// The spring of a change; null uses [CarbonMotion.state].
  final ({double dampingRatio, double stiffness})? spring;

  @override
  State<CarbonFrame> createState() => _CarbonFrameState();
}

class _CarbonFrameState extends State<CarbonFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: 1,
  );
  late CarbonDecoration _from = widget.decoration;
  late CarbonDecoration _to = widget.decoration;
  CarbonThemeData? _theme;

  @override
  void didUpdateWidget(CarbonFrame old) {
    super.didUpdateWidget(old);
    if (widget.decoration == _to) return;
    _from = CarbonDecoration.lerp(_from, _to, _t.value);
    _to = widget.decoration;
    final theme = CarbonTheme.of(context);
    final themed =
        _theme != null && !identical(theme, _theme) && theme != _theme;
    if (themed || rawReduceMotionOf(context)) {
      _t
        ..stop()
        ..value = 1;
      _from = _to;
      return;
    }
    final s = widget.spring ?? CarbonMotion.of(context).stateSpring;
    _t
      ..value = 0
      ..springTo(
        1,
        rawSpring(dampingRatio: s.dampingRatio, stiffness: s.stiffness),
      );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _theme = CarbonTheme.of(context);
    final direction = Directionality.of(context);
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => CustomPaint(
        painter: CarbonDecorationPainter(
          decoration: _t.value >= 1
              ? _to
              : CarbonDecoration.lerp(_from, _to, _t.value),
          textDirection: direction,
        ),
        child: child,
      ),
    );
  }
}

/// A line along one side of [child].
///
/// ```dart
/// CarbonRule(color: colors.borderSubtle01, side: CarbonSide.bottom)
/// ```
///
/// {@category Lists and data}
class CarbonRule extends StatelessWidget {
  /// A line along [side] of [child].
  const CarbonRule({
    super.key,
    required this.color,
    this.side = CarbonSide.bottom,
    this.width = 1,
    this.child,
  });

  /// Its colour.
  final Color color;

  /// The side it is on.
  final CarbonSide side;

  /// Its thickness.
  final double width;

  /// What it is on.
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: CarbonDecorationPainter(
      decoration: CarbonDecoration(
        rules: [CarbonLine(side: side, color: color, width: width)],
      ),
      textDirection: Directionality.of(context),
    ),
    child: child,
  );
}

/// Carbon's focus border, just inside [child], while [shown]. It has the corners of [decoration], or of [child] when
/// that is a [CarbonFrame].
///
/// ```dart
/// CarbonFocusBorder(shown: focused, child: box)
/// ```
///
/// {@category Theme}
class CarbonFocusBorder extends StatelessWidget {
  /// A focus border around [child].
  const CarbonFocusBorder({
    super.key,
    required this.shown,
    required this.child,
    this.color,
    this.width = 2,
    this.filled = false,
    this.inset = EdgeInsets.zero,
    this.decoration,
  });

  /// Whether the border shows.
  final bool shown;

  /// What has the focus.
  final Widget child;

  /// Its colour; null uses the theme's focus colour.
  final Color? color;

  /// Its width.
  final double width;

  /// Whether there is a thin line in the page's colour inside it. Set it for a widget with a strong colour, on which
  /// the border alone would be hard to see.
  final bool filled;

  /// How far inside [child] it is; negative values put it outside.
  final EdgeInsets inset;

  /// What it takes its corners from; null uses [child] when that is a [CarbonFrame], and square corners otherwise.
  final CarbonDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final color = this.color ?? theme.colors.focus;
    final plane =
        decoration ??
        switch (child) {
          CarbonFrame(:final decoration) => decoration,
          _ => null,
        };
    final direction = Directionality.of(context);
    final duration = rawReduceMotionOf(context)
        ? Duration.zero
        : RawMotion.durationOf(theme.motion.focus);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: shown ? 1 : 0),
      duration: duration,
      builder: (context, t, child) => CustomPaint(
        foregroundPainter: t <= 0.001
            ? null
            : _FocusBorderPainter(
                color: color.withValues(alpha: color.a * t),
                ring: filled
                    ? theme.colors.background.withValues(
                        alpha: theme.colors.background.a * t,
                      )
                    : null,
                width: width,
                inset: inset,
                plane: plane,
                direction: direction,
              ),
        child: child,
      ),
      child: child,
    );
  }
}

class _FocusBorderPainter extends CustomPainter {
  const _FocusBorderPainter({
    required this.color,
    required this.ring,
    required this.width,
    required this.inset,
    required this.plane,
    required this.direction,
  });

  final Color color;
  final Color? ring;
  final double width;
  final EdgeInsets inset;
  final CarbonDecoration? plane;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final box = inset.deflateRect(Offset.zero & size);
    void line(double inside, double width, Color color) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width;
      final plane = this.plane;
      if (plane == null) {
        canvas.drawRect(box.deflate(inside), paint);
      } else {
        canvas.drawPath(
          carbonOutlineOutside(plane, box, -inside, direction),
          paint,
        );
      }
    }

    line(width / 2, width, color);
    if (ring case final ring?) line(width + 0.5, 1, ring);
  }

  @override
  bool shouldRepaint(_FocusBorderPainter old) =>
      old.color != color ||
      old.ring != ring ||
      old.width != width ||
      old.inset != inset ||
      old.plane != plane ||
      old.direction != direction;
}

/// A background one layer above the one at [context], such as for a card. Put its content in [CarbonLayer.above].
///
/// {@category Theme}
CarbonDecoration carbonSurface(
  BuildContext context, {
  Color? overlayColor,
  BorderRadiusGeometry radii = BorderRadiusDirectional.zero,
}) => CarbonDecoration(
  fill: CarbonLayer.nextOf(context),
  overlayColor: overlayColor,
  radii: radii,
);

/// Sets how many layers above the page [child] is, which gives backgrounds their colour: a field on a card has another
/// grey than one on the page. A card, a dialog and a side panel set it for their content.
///
/// ```dart
/// CarbonLayer(level: CarbonLayer.levelOf(context) + 1, child: body)
/// ```
///
/// {@category Theme}
class CarbonLayer extends InheritedWidget {
  /// [child] on layer [level].
  const CarbonLayer({super.key, required this.level, required super.child});

  /// [child] one layer above the one at [context].
  static Widget above(BuildContext context, {required Widget child}) =>
      CarbonLayer(level: levelOf(context) + 1, child: child);

  /// The number of layers above the page, which is 0.
  final int level;

  /// The layer at [context]; 0 is the page.
  static int levelOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CarbonLayer>()?.level ?? 0;

  /// The background colour of the layer at [context].
  static Color colorOf(BuildContext context) =>
      CarbonTheme.of(context).colors.layerAt(levelOf(context));

  /// The background colour one layer above the one at [context].
  static Color nextOf(BuildContext context) =>
      CarbonTheme.of(context).colors.layerAt(levelOf(context) + 1);

  @override
  bool updateShouldNotify(CarbonLayer old) => level != old.level;
}
