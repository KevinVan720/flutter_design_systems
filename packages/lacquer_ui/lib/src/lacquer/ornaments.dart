/// Art Deco's decorations as widgets: the border with cut corners, a fan,
/// lines, bands, a diamond and a seal.
///
/// Use them beside text, not behind it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'border.dart';
import 'paint.dart';
import 'steps.dart';
import 'theme.dart';

/// An outline whose corners are cut by [step], as Art Deco's cards, dialogs and
/// sheets have.
///
/// ```dart
/// ShapeDecoration(color: c.surface, shape: const LacquerDecoBorder(cut: 10))
/// ```
class LacquerDecoBorder extends OutlinedBorder {
  /// An outline with corners cut by [cut] or [corners].
  const LacquerDecoBorder({
    super.side,
    this.cut = 10,
    this.corners,
    this.step = LacquerStep.setback,
    this.foot = true,
  });

  /// How far each corner is cut along its two sides.
  final double cut;

  /// How far each corner is cut, in place of [cut]: `x` along the top or the
  /// bottom, `y` along the side. Null uses [cut] for all four.
  final BorderRadiusGeometry? corners;

  /// How the corners are cut.
  final LacquerStep step;

  /// Whether the bottom corners are cut too; false keeps them square, as on a
  /// sheet.
  final bool foot;

  /// How far each corner is cut in [rect].
  BorderRadius cutsFor(Rect rect, {TextDirection? textDirection}) =>
      corners?.resolve(textDirection) ??
      BorderRadius.circular(
        math.max(0.0, math.min(cut, rect.shortestSide / 2)),
      );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  /// The outline of [rect]. A [cut] of 0 or more replaces the border's own.
  Path pathFor(Rect rect, {double cut = -1, TextDirection? textDirection}) =>
      cut >= 0
      ? lacquerCutPath(
          rect,
          BorderRadius.circular(
            math.max(0.0, math.min(cut, rect.shortestSide / 2)),
          ),
          step: step,
          foot: foot,
        )
      : lacquerCutPath(
          rect,
          cutsFor(rect, textDirection: textDirection),
          step: step,
          foot: foot,
        );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      pathFor(rect.deflate(side.strokeInset), textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      pathFor(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    if (side.color.a == 1) {
      final at = rect.deflate(side.width / 2);
      final rects = lacquerLineRects(
        lacquerCutCorners(
          at,
          cutsFor(at, textDirection: textDirection),
          step: step,
          foot: foot,
        ),
        side.width,
        closed: true,
      );
      if (rects != null) {
        final brass = Paint()..color = side.color;
        for (final rect in rects) {
          canvas.drawRect(rect, brass);
        }
        return;
      }
    }
    canvas.drawPath(
      pathFor(rect.deflate(side.width / 2), textDirection: textDirection),
      side.toPaint()..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  LacquerDecoBorder scale(double t) => LacquerDecoBorder(
    side: side.scale(t),
    cut: cut * t,
    corners: corners == null ? null : corners! * t,
    step: step,
    foot: foot,
  );

  @override
  LacquerDecoBorder copyWith({
    BorderSide? side,
    double? cut,
    BorderRadiusGeometry? corners,
    LacquerStep? step,
    bool? foot,
  }) => LacquerDecoBorder(
    side: side ?? this.side,
    cut: cut ?? this.cut,
    corners: corners ?? this.corners,
    step: step ?? this.step,
    foot: foot ?? this.foot,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is LacquerDecoBorder
      ? LacquerDecoBorder(
          side: BorderSide.lerp(a.side, side, t),
          cut: a.cut + (cut - a.cut) * t,
          corners: a.corners == null && corners == null
              ? null
              : BorderRadiusGeometry.lerp(
                  a.corners ?? BorderRadius.circular(a.cut),
                  corners ?? BorderRadius.circular(cut),
                  t,
                ),
          step: t < 0.5 ? a.step : step,
          foot: t < 0.5 ? a.foot : foot,
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is LacquerDecoBorder
      ? LacquerDecoBorder(
          side: BorderSide.lerp(side, b.side, t),
          cut: cut + (b.cut - cut) * t,
          corners: corners == null && b.corners == null
              ? null
              : BorderRadiusGeometry.lerp(
                  corners ?? BorderRadius.circular(cut),
                  b.corners ?? BorderRadius.circular(b.cut),
                  t,
                ),
          step: t < 0.5 ? step : b.step,
          foot: t < 0.5 ? foot : b.foot,
        )
      : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) =>
      other is LacquerDecoBorder &&
      other.side == side &&
      other.cut == cut &&
      other.corners == corners &&
      other.step == step &&
      other.foot == foot;

  @override
  int get hashCode => Object.hash(side, cut, corners, step, foot);

  @override
  String toString() =>
      'LacquerDecoBorder($side, cut: $cut, corners: $corners, step: ${step.name}, foot: $foot)';
}

/// A fan of rays, such as for an empty page. A screen reader skips it.
///
/// ```dart
/// const LacquerFan(width: 64)
/// ```
class LacquerFan extends StatelessWidget {
  /// A fan [width] wide.
  const LacquerFan({super.key, this.width = 72, this.color, this.opacity = 1});

  /// Its width. It is half as high.
  final double width;

  /// Its colour; null uses the theme's metal colour.
  final Color? color;

  /// Its opacity, from 0 to 1.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    final colors = color == null ? c : c.copyWith(metal: color);
    return ExcludeSemantics(
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(
          size: Size(width, width / 2),
          painter: _FanPainter(colors),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

class _FanPainter extends CustomPainter {
  const _FanPainter(this.colors);

  final LacquerColors colors;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintSunburst(
    canvas,
    Offset(size.width / 2, size.height),
    size.width / 2 - 1,
    colors,
    backing: const Color(0x00000000),
  );

  @override
  bool shouldRepaint(_FanPainter old) => old.colors != colors;
}

/// Three lines beside the title of a section. A screen reader skips them.
///
/// ```dart
/// const LacquerSpeedLines()
/// ```
class LacquerSpeedLines extends StatelessWidget {
  /// Lines that fill the width.
  const LacquerSpeedLines({super.key, this.color});

  /// Their colour; null uses the theme's metal colour.
  final Color? color;

  /// Their height.
  static const double height = 11;

  @override
  Widget build(BuildContext context) {
    final c = color ?? LacquerTheme.of(context).colors.metal;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _SpeedPainter(c, Directionality.of(context)),
        ),
      ),
    );
  }
}

class _SpeedPainter extends CustomPainter {
  const _SpeedPainter(this.color, this.direction);

  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintSpeedLines(
    canvas,
    Offset.zero & size,
    color,
    direction: direction,
  );

  @override
  bool shouldRepaint(_SpeedPainter old) =>
      old.color != color || old.direction != direction;
}

/// A band with a zigzag, for below an app bar. A screen reader skips it.
///
/// ```dart
/// const LacquerZigzagBand()
/// ```
class LacquerZigzagBand extends StatelessWidget {
  /// A band that fills the width.
  const LacquerZigzagBand({super.key, this.color});

  /// Its colour; null uses the theme's metal colour.
  final Color? color;

  /// The height.
  static const double height = 9;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ZigzagPainter(color == null ? c : c.copyWith(metal: color)),
        ),
      ),
    );
  }
}

class _ZigzagPainter extends CustomPainter {
  const _ZigzagPainter(this.colors);

  final LacquerColors colors;

  @override
  void paint(Canvas canvas, Size size) =>
      lacquerPaintZigzagBand(canvas, Offset.zero & size, colors);

  @override
  bool shouldRepaint(_ZigzagPainter old) => old.colors != colors;
}

/// The theme's frame as a band, as below an app bar. A screen reader skips it.
///
/// ```dart
/// const LacquerFrameBand()
/// ```
class LacquerFrameBand extends StatelessWidget {
  /// A band that fills the width.
  const LacquerFrameBand({super.key, this.fill, this.color, this.style});

  /// The colour it is on; null uses the page's background.
  final Color? fill;

  /// Its colour; null uses the theme's metal colour.
  final Color? color;

  /// Its style.
  ///
  /// Uses only [LacquerFrameSlots.frame], [LacquerFrameSlots.pitch] and
  /// [LacquerFrameSlots.structure]. What it leaves out comes from the theme's
  /// [LacquerOrnament].
  final LacquerStyle? style;

  /// Its height for most frames. The wide ones have [wideHeight].
  static const double height = 9;

  /// Its height for [LacquerFrame.diamondChain] and [LacquerFrame.cloudScroll].
  static const double wideHeight = 14;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final frame = LacquerFrameChoice.of(
      theme.ornament,
      RawStyleOf([style], const {}),
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: lacquerFrameBandHeight(frame.frame),
        width: double.infinity,
        child: CustomPaint(
          painter: _FrameBandPainter(
            color == null ? theme.colors : theme.colors.copyWith(metal: color),
            frame,
            fill ?? theme.colors.background,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _FrameBandPainter extends CustomPainter {
  const _FrameBandPainter(this.colors, this.frame, this.fill);

  final LacquerColors colors;
  final LacquerFrameChoice frame;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintFrameBand(
    canvas,
    Offset.zero & size,
    colors,
    frame.frame,
    fill: fill,
    pitch: frame.pitch,
    structure: frame.structure,
  );

  @override
  bool shouldRepaint(_FrameBandPainter old) =>
      old.colors != colors || old.frame != frame || old.fill != fill;
}

/// A band of eggshell mosaic, such as at the bottom of a card. A screen reader
/// skips it.
///
/// ```dart
/// const LacquerEggshellBand()
/// ```
class LacquerEggshellBand extends StatelessWidget {
  /// A band that fills the width.
  const LacquerEggshellBand({super.key, this.color});

  /// The colour of its line; null uses the theme's metal colour.
  final Color? color;

  /// The height.
  static const double height = 12;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _EggshellPainter(
            color == null ? c : c.copyWith(metal: color),
          ),
        ),
      ),
    );
  }
}

class _EggshellPainter extends CustomPainter {
  const _EggshellPainter(this.colors);

  final LacquerColors colors;

  @override
  void paint(Canvas canvas, Size size) =>
      lacquerPaintEggshellBand(canvas, Offset.zero & size, colors);

  @override
  bool shouldRepaint(_EggshellPainter old) => old.colors != colors;
}

/// A small diamond, such as before the items of a list. A screen reader skips
/// it.
///
/// ```dart
/// const LacquerLozenge(size: 8)
/// ```
class LacquerLozenge extends StatelessWidget {
  /// A diamond.
  const LacquerLozenge({super.key, this.size = 8, this.color});

  /// Its width and height.
  final double size;

  /// Its colour; null uses the theme's metal colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? LacquerTheme.of(context).colors.metal;
    return ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: _LozengePainter(c)),
    );
  }
}

class _LozengePainter extends CustomPainter {
  const _LozengePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lacquerLozengePath(size.center(Offset.zero), size),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_LozengePainter old) => old.color != color;
}

/// A red mark with an exclamation mark, as at the end of a field with an error.
///
/// A screen reader skips it, so say what is wrong in a text too.
///
/// ```dart
/// const LacquerSeal()
/// ```
class LacquerSeal extends StatelessWidget {
  /// A red mark.
  const LacquerSeal({super.key, this.size = 20, this.color});

  /// Its width and height.
  final double size;

  /// Its colour; null uses [LacquerColors.seal].
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _SealPainter(color ?? LacquerTheme.of(context).colors.seal),
    ),
  );
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      lacquerPaintSeal(canvas, size.center(Offset.zero), size.width, color);

  @override
  bool shouldRepaint(_SealPainter old) => old.color != color;
}
