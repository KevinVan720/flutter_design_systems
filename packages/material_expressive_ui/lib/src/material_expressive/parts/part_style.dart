/// Reads the style of a component.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../theme.dart';
import 'corners.dart';
import 'style_layers.dart';
import 'style_side.dart';

/// The style of a component over that of the theme, for its current states.
@immutable
class ExpressivePartStyle {
  /// The [style] over the [theme], for [states].
  ExpressivePartStyle(
    ExpressiveComponentThemeData theme,
    ExpressiveComponentThemeData? style, [
    this.states = const <WidgetState>{},
  ]) : layered = theme.layeredUnder(style);

  /// Both styles together.
  final ExpressiveComponentThemeData layered;

  /// The states.
  final Set<WidgetState> states;

  /// The background colour; null when no style has one.
  Color? get background => layered.backgroundColor?.resolve(states);

  /// The colour of text and icons; null when no style has one.
  Color? get foreground => layered.foregroundColor?.resolve(states);

  /// The colour of the border; null when no style has one.
  Color? get outline => expressiveStyleOutline(layered.outline, states);

  /// The border; null when no style has one.
  BorderSide? get side => expressiveStyleSide(layered.side, states);

  /// The shape; null when no style has one.
  OutlinedBorder? get shape => layered.shape?.resolve(states);

  /// The corners that replace those of the shape; null when no style has them.
  RawCorners? get corners => layered.corners?.resolve(states);

  /// The padding; null when no style has one.
  EdgeInsetsGeometry? get padding => layered.padding?.resolve(states);

  /// The least size; null when no style has one.
  Size? get minimumSize => layered.minimumSize?.resolve(states);

  /// The text style; null when no style has one.
  TextStyle? get textStyle => layered.textStyle?.resolve(states);

  /// The size of the icons; null when no style has one.
  double? get iconSize => layered.iconSize?.resolve(states);

  /// The colour of the icons; null when no style has one.
  Color? get iconColor => layered.iconColor?.resolve(states);

  /// The radius of the corners; null when no style has one.
  BorderRadiusGeometry? get borderRadius =>
      layered.borderRadius?.resolve(states);

  /// The greatest size; null when no style has one.
  Size? get maximumSize => layered.maximumSize?.resolve(states);

  /// The fixed size; null when no style has one.
  Size? get fixedSize => layered.fixedSize?.resolve(states);

  /// The cursor; null when no style has one.
  MouseCursor? get mouseCursor => layered.mouseCursor?.resolve(states);

  /// The elevation; null when no style has one.
  double? get elevation => layered.elevation?.resolve(states);

  /// The shadows; null when no style has them.
  List<BoxShadow>? get shadows => layered.shadows?.resolve(states);

  /// The style for the buttons in this component; null when both styles are
  /// empty.
  ExpressiveComponentThemeData? get forParts =>
      layered.isEmpty ? null : layered;

  /// The style for a component that is always in the [extra] states, such as
  /// the current page.
  ExpressiveComponentThemeData? forPartsIn(Set<WidgetState> extra) {
    if (layered.isEmpty) return null;
    WidgetStateProperty<T>? add<T>(WidgetStateProperty<T>? p) => p == null
        ? null
        : WidgetStateProperty.resolveWith<T>(
            (Set<WidgetState> states) =>
                p.resolve(<WidgetState>{...states, ...extra}),
          );
    return ExpressiveComponentThemeData(
      backgroundColor: add(layered.backgroundColor),
      foregroundColor: add(layered.foregroundColor),
      outline: add(layered.outline),
      overlayColor: add(layered.overlayColor),
      side: add(layered.side),
      shape: add(layered.shape),
      corners: add(layered.corners),
      padding: add(layered.padding),
      minimumSize: add(layered.minimumSize),
      textStyle: add(layered.textStyle),
      iconSize: add(layered.iconSize),
      iconColor: add(layered.iconColor),
      borderRadius: add(layered.borderRadius),
      maximumSize: add(layered.maximumSize),
      fixedSize: add(layered.fixedSize),
      alignment: layered.alignment,
      mouseCursor: add(layered.mouseCursor),
      elevation: add(layered.elevation),
      shadows: add(layered.shadows),
      tapTargetSize: layered.tapTargetSize,
      motion: layered.motion,
      backgroundBuilder: layered.backgroundBuilder == null
          ? null
          : (context, states, child) => layered.backgroundBuilder!(
              context,
              <WidgetState>{...states, ...extra},
              child,
            ),
      foregroundBuilder: layered.foregroundBuilder == null
          ? null
          : (context, states, child) => layered.foregroundBuilder!(
              context,
              <WidgetState>{...states, ...extra},
              child,
            ),
    );
  }

  /// The [base] style with the text style and the colour from this style over
  /// it.
  TextStyle text(TextStyle base, {Color? color}) {
    final own = textStyle;
    final merged = own == null ? base : base.merge(own);
    final ink = foreground ?? own?.color ?? color;
    return ink == null ? merged : merged.copyWith(color: ink);
  }

  /// [child] with the background, border, shape, shadows, size and builders of
  /// this style.
  Widget paint(ExpressiveThemeData theme, Widget child) {
    final ground = background;
    var outline = layered.outlineIn(theme, states);
    final edge =
        side ??
        (this.outline == null ? null : BorderSide(color: this.outline!));
    final cornersGiven = corners;
    final raw = shadows;
    final lift = elevation;
    var out = child;
    final glyphs = iconColor;
    if (glyphs != null) {
      out = IconTheme.merge(
        data: IconThemeData(color: glyphs),
        child: out,
      );
    }
    final front = layered.foregroundBuilder;
    if (front != null) {
      out = Builder(builder: (context) => front(context, states, out));
    }
    final alignment = layered.alignment;
    if (alignment != null) {
      out = Align(
        alignment: alignment,
        widthFactor: 1,
        heightFactor: 1,
        child: out,
      );
    }
    final behind = layered.backgroundBuilder;
    if (ground != null ||
        outline != null ||
        edge != null ||
        cornersGiven != null ||
        raw != null ||
        lift != null ||
        behind != null) {
      outline ??= const RoundedRectangleBorder();
      if (cornersGiven != null) {
        outline = expressiveCornersOver(theme, cornersGiven, outline);
      }
      if (edge != null) outline = outline.copyWith(side: edge);
      final face = outline;
      if (behind != null) {
        out = Stack(
          children: [
            Positioned.fill(
              child: Builder(
                builder: (context) => ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: face,
                    textDirection: Directionality.maybeOf(context),
                  ),
                  child: behind(context, states, null),
                ),
              ),
            ),
            out,
          ],
        );
      }
      out = DecoratedBox(
        decoration: ShapeDecoration(color: ground, shape: face, shadows: raw),
        child: out,
      );
      // An elevation casts in the theme's light under the container.
      if (lift != null && lift > 0) {
        out = ExpressiveCastShadow(shape: face, elevation: lift, child: out);
      }
    }
    final constraints = expressiveSizeConstraints(
      minimumSize,
      maximumSize,
      fixedSize,
    );
    if (constraints != null) {
      out = ConstrainedBox(constraints: constraints, child: out);
    }
    return out;
  }
}

/// Draws the shadows of a style under [child].
///
/// ```dart
/// ExpressiveCastShadow(shape: const StadiumBorder(), elevation: 3, child: const SizedBox(width: 96, height: 40))
/// ```
class ExpressiveCastShadow extends StatelessWidget {
  /// The shadows of [elevation] and [shadows] under [child].
  const ExpressiveCastShadow({
    required this.shape,
    required this.child,
    this.elevation,
    this.shadows,
    super.key,
  });

  /// The shape of the shadows.
  final ShapeBorder shape;

  /// The elevation; null for none.
  final double? elevation;

  /// More shadows; null for none.
  final List<BoxShadow>? shadows;

  /// The widget over the shadows.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ShapeBorder>('shape', shape))
      ..add(DoubleProperty('elevation', elevation, defaultValue: null))
      ..add(
        IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final dp = elevation ?? 0;
    final raw = shadows ?? const <BoxShadow>[];
    if (dp <= 0 && raw.isEmpty) return child;
    return CustomPaint(
      painter: _CastShadow(
        context.expressiveTheme.elevation,
        shape,
        dp,
        raw,
        Directionality.maybeOf(context),
      ),
      child: child,
    );
  }
}

class _CastShadow extends CustomPainter {
  _CastShadow(this.light, this.shape, this.dp, this.raw, this.direction);
  final ExpressiveElevation light;
  final ShapeBorder shape;
  final double dp;
  final List<BoxShadow> raw;
  final TextDirection? direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (dp > 0) {
      light.paintShadow(
        canvas,
        shape.getOuterPath(rect, textDirection: direction),
        dp,
      );
    }
    for (final shadow in raw) {
      canvas.drawPath(
        shape.getOuterPath(
          rect.shift(shadow.offset).inflate(shadow.spreadRadius),
          textDirection: direction,
        ),
        shadow.toPaint(),
      );
    }
  }

  @override
  bool shouldRepaint(_CastShadow old) =>
      old.light != light ||
      old.shape != shape ||
      old.dp != dp ||
      !listEquals(old.raw, raw) ||
      old.direction != direction;
}

/// The sizes that a component can have: the sizes from the style over its [own]
/// least size.
///
/// ```dart
/// expressiveStyleBounds(const Size(64, 56), fixed: const Size(200, 40))
/// ```
BoxConstraints expressiveStyleBounds(
  Size own, {
  Size? minimum,
  Size? maximum,
  Size? fixed,
}) => expressiveSizeConstraints(
  Size(
    math.min(
      minimum?.width ?? (fixed != null && fixed.width.isFinite ? 0 : own.width),
      maximum?.width ?? double.infinity,
    ),
    math.min(
      minimum?.height ??
          (fixed != null && fixed.height.isFinite ? 0 : own.height),
      maximum?.height ?? double.infinity,
    ),
  ),
  maximum,
  fixed,
)!;

/// The sizes that a component can have, from the sizes of its style; null when
/// all are null.
BoxConstraints? expressiveSizeConstraints(
  Size? minimum,
  Size? maximum,
  Size? fixed,
) {
  if (minimum == null && maximum == null && fixed == null) return null;
  var constraints = BoxConstraints(
    minWidth: minimum?.width ?? 0,
    minHeight: minimum?.height ?? 0,
    maxWidth: maximum?.width ?? double.infinity,
    maxHeight: maximum?.height ?? double.infinity,
  );
  if (fixed != null) {
    final size = constraints.constrain(fixed);
    if (size.width.isFinite) {
      constraints = constraints.copyWith(
        minWidth: size.width,
        maxWidth: size.width,
      );
    }
    if (size.height.isFinite) {
      constraints = constraints.copyWith(
        minHeight: size.height,
        maxHeight: size.height,
      );
    }
  }
  return constraints;
}
