// What a style gives a Sketch part, slot by slot: its box's size, its
// outline and line, its words and glyphs, the layers an app draws under and
// over it, its cursor, its target and its motion. Each helper leaves a part
// untouched by a style exactly as it was.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../pencil.dart';
import '../theme.dart';

/// The mouse cursor of a component that can be pressed, for
/// `RawButton.mouseCursor`: the first [RawStyle.mouseCursor] in [layers],
/// otherwise a hand, or an arrow when it is disabled.
///
/// Null if no style in [layers] has a cursor.
///
/// ```dart
/// RawButton(mouseCursor: sketchCursor([style, theme.cardStyle]), onPressed: open, builder: build)
/// ```
MouseCursor? sketchCursor(List<RawStyle?> layers) =>
    layers.any((layer) => layer?.mouseCursor != null)
    ? WidgetStateMouseCursor.resolveWith(
        (states) =>
            RawStyleOf(layers, states).mouseCursor ??
            (states.contains(WidgetState.disabled)
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click),
      )
    : null;

/// The sizes in [style] as constraints. `fixedSize` wins over `minimumSize` and
/// `maximumSize`. Where the style has none, the given values are used.
///
/// ```dart
/// ConstrainedBox(constraints: sketchConstraints(RawStyleOf([style], const {}), minHeight: 44), child: row)
/// ```
BoxConstraints sketchConstraints(
  RawStyleOf style, {
  double minWidth = 0,
  double minHeight = 0,
  double maxWidth = double.infinity,
  double maxHeight = double.infinity,
}) {
  final fixed = style.fixedSize;
  final least = style.minimumSize;
  final most = style.maximumSize;
  if (fixed == null && least == null && most == null) {
    return BoxConstraints(
      minWidth: minWidth,
      minHeight: minHeight,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }
  double low(double? f, double? lo, double? hi, double own) =>
      f != null && f.isFinite
      ? f
      : (lo ?? (hi == null ? own : math.min(own, hi)));
  double high(double? f, double? hi, double own) =>
      f != null && f.isFinite ? f : (hi ?? own);
  return BoxConstraints(
    minWidth: low(fixed?.width, least?.width, most?.width, minWidth),
    minHeight: low(fixed?.height, least?.height, most?.height, minHeight),
    maxWidth: high(fixed?.width, most?.width, maxWidth),
    maxHeight: high(fixed?.height, most?.height, maxHeight),
  ).normalize();
}

/// [child] with the sizes in [style], or with the given values where the style
/// has none.
///
/// ```dart
/// sketchSized(RawStyleOf([style], states), face, minHeight: 40)
/// ```
Widget sketchSized(
  RawStyleOf style,
  Widget child, {
  double minWidth = 0,
  double minHeight = 0,
  double maxWidth = double.infinity,
  double maxHeight = double.infinity,
}) =>
    style.fixedSize == null &&
        style.minimumSize == null &&
        style.maximumSize == null &&
        minWidth == 0 &&
        minHeight == 0 &&
        maxWidth == double.infinity &&
        maxHeight == double.infinity
    ? child
    : ConstrainedBox(
        constraints: sketchConstraints(
          style,
          minWidth: minWidth,
          minHeight: minHeight,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        ),
        child: child,
      );

/// The size of a control that is [own] by default, such as a checkbox:
/// `fixedSize` in [style] replaces it, and `minimumSize` and `maximumSize`
/// limit it. Without [least], `minimumSize` isn't used.
///
/// ```dart
/// sketchControlSize(RawStyleOf([style], states), const Size.square(22))
/// ```
Size sketchControlSize(RawStyleOf style, Size own, {bool least = true}) {
  final fixed = style.fixedSize;
  final lowest = least ? style.minimumSize : null;
  final most = style.maximumSize;
  double side(double own, double? f, double? lo, double? hi) {
    var v = f != null && f.isFinite ? f : own;
    if (lo != null) v = math.max(v, lo);
    return hi == null ? v : math.min(v, hi);
  }

  return Size(
    side(own.width, fixed?.width, lowest?.width, most?.width),
    side(own.height, fixed?.height, lowest?.height, most?.height),
  );
}

/// The outline of [decoration] in [rect], for example to clip an image to it.
Path sketchDecorationOutline(
  SketchDecoration decoration,
  Rect rect,
  TextDirection direction,
) {
  final shape = decoration.shape;
  if (shape != null) return shape.getOuterPath(rect, textDirection: direction);
  if (decoration.round) return Path()..addOval(rect);
  return Path()..addRRect(decoration.radii.resolve(direction).toRRect(rect));
}

/// [decoration] for something that is [inset] inside it, with corners that are
/// smaller by as much.
SketchDecoration sketchNested(
  SketchDecoration decoration,
  double inset,
  TextDirection direction,
) {
  if (decoration.round || decoration.shape != null || inset == 0) {
    return decoration;
  }
  final r = decoration.radii.resolve(direction);
  Radius less(Radius c) =>
      Radius.elliptical(math.max(0, c.x - inset), math.max(0, c.y - inset));
  return decoration.copyWith(
    radii: BorderRadius.only(
      topLeft: less(r.topLeft),
      topRight: less(r.topRight),
      bottomLeft: less(r.bottomLeft),
      bottomRight: less(r.bottomRight),
    ),
  );
}

/// Clips to the outline of a [SketchDecoration].
class SketchDecorationClipper extends CustomClipper<Path> {
  /// Clips to the outline of [decoration].
  const SketchDecorationClipper(this.decoration, this.direction);

  /// The decoration whose outline is used.
  final SketchDecoration decoration;

  /// The reading direction, for corners at the start and the end.
  final TextDirection direction;

  @override
  Path getClip(Size size) =>
      sketchDecorationOutline(decoration, Offset.zero & size, direction);

  @override
  bool shouldReclip(SketchDecorationClipper old) =>
      old.decoration != decoration || old.direction != direction;
}

/// [child] with a tap target of at least the smallest size in [RawTapTargets].
/// [RawStyle.tapTargetSize] can only make it larger.
///
/// Returns [child] itself if [style] sets neither a tap target, a fixed nor a
/// largest size, unless [always] is true.
///
/// ```dart
/// sketchTarget(RawStyleOf([style], states), face)
/// ```
Widget sketchTarget(RawStyleOf style, Widget child, {bool always = false}) {
  final given = style.tapTargetSize;
  if (given == null &&
      !always &&
      style.fixedSize == null &&
      style.maximumSize == null) {
    return child;
  }
  return Builder(
    builder: (context) {
      final floor = RawTapTargets.of(context).sizeOn();
      return RawTapTargetPadding(
        minSize: given == null
            ? floor
            : Size(
                math.max(floor.width, given.width),
                math.max(floor.height, given.height),
              ),
        child: child,
      );
    },
  );
}

/// Whether [style] has a shape, a border radius or corners.
///
/// ```dart
/// sketchShaped(RawStyleOf([style, theme.cardStyle], const {}))
/// ```
bool sketchShaped(RawStyleOf style) =>
    style.shape != null || style.borderRadius != null || style.corners != null;

/// The states whose outline colour a style changes only if it names them.
const Set<WidgetState> _ownLineStates = {
  WidgetState.error,
  WidgetState.disabled,
};

/// The colour of an outline: [RawStyle.side], then [RawStyle.sideColor], then
/// [own].
///
/// With an error or when disabled, it stays [own], unless [style] has a
/// different colour for that state.
///
/// ```dart
/// sketchLineColor(RawStyleOf([style], {WidgetState.error}), c.danger)
/// ```
Color? sketchLineColor(RawStyleOf style, Color? own) {
  final side = style.side;
  final held = style.states.intersection(_ownLineStates);
  if (held.isEmpty) return side?.color ?? style.sideColor ?? own;
  final calm = style.at(style.states.difference(held));
  if (side != null && side.color != calm.side?.color) return side.color;
  final edge = style.sideColor;
  if (edge != null && edge != calm.sideColor) return edge;
  return own;
}

/// [own] with the background, the outline, the shape and the shadows of
/// [style]. [corners] are the component's own corners, and [size] its size, for
/// corners that depend on it.
///
/// ```dart
/// sketchDecoration(theme, layered, SketchDecoration(fill: c.raised, edge: c.pencil), corners: const RawCorners.all(RawCorner.medium))
/// ```
SketchDecoration sketchDecoration(
  SketchThemeData theme,
  RawStyleOf style,
  SketchDecoration own, {
  RawCorners? corners,
  Size size = const Size(120, 48),
}) {
  final side = style.side;
  final none = side != null && side.style == BorderStyle.none;
  final shape = style.shape;
  final radius = style.borderRadius;
  final steps = style.corners;
  return SketchDecoration(
    fill: style.backgroundColor ?? own.fill,
    edge: none ? null : sketchLineColor(style, own.edge),
    stroke: none ? own.stroke : side?.width ?? own.stroke,
    emphasis: own.emphasis,
    emphasisColor: own.emphasisColor,
    overlay: own.overlay,
    hatch: own.hatch,
    hatchBand: own.hatchBand,
    focus: own.focus,
    round: shape == null && radius == null && steps == null && own.round,
    radii:
        radius ??
        (steps == null
            ? own.radii
            : theme.radiiFor(corners ?? steps, size, override: steps)),
    wobbleScale: own.wobbleScale,
    shape: shape ?? own.shape,
    shadows: style.shadows ?? own.shadows,
    drawnShadow: own.drawnShadow,
  );
}

/// [own] with only the shape and the shadows of [style], and not its background
/// and outline.
SketchDecoration sketchOutline(
  SketchThemeData theme,
  RawStyleOf style,
  SketchDecoration own, {
  RawCorners? corners,
  Size size = const Size(120, 48),
}) {
  final shape = style.shape;
  final radius = style.borderRadius;
  final steps = style.corners;
  return SketchDecoration(
    fill: own.fill,
    edge: own.edge,
    stroke: own.stroke,
    emphasis: own.emphasis,
    emphasisColor: own.emphasisColor,
    overlay: own.overlay,
    hatch: own.hatch,
    hatchBand: own.hatchBand,
    focus: own.focus,
    round: shape == null && radius == null && steps == null && own.round,
    radii:
        radius ??
        (steps == null
            ? own.radii
            : theme.radiiFor(corners ?? steps, size, override: steps)),
    wobbleScale: own.wobbleScale,
    shape: shape ?? own.shape,
    shadows: style.shadows ?? own.shadows,
    drawnShadow: own.drawnShadow,
  );
}

/// Gives [child] the text style, the colours and the icon size of [style], or
/// the given ones where the style has none.
///
/// ```dart
/// sketchContent(layered, text: theme.textTheme.body, foreground: c.text, iconSize: 18, child: row)
/// ```
Widget sketchContent(
  RawStyleOf style, {
  TextStyle? text,
  Color? foreground,
  double? iconSize,
  Color? iconColor,
  required Widget child,
}) {
  if (text == null &&
      foreground == null &&
      iconSize == null &&
      iconColor == null &&
      style.foregroundColor == null &&
      style.textStyle == null &&
      style.iconColor == null &&
      style.iconSize == null) {
    return child;
  }
  final words = style.foregroundColor ?? foreground;
  final merged = (text ?? const TextStyle())
      .merge(style.textStyle)
      .copyWith(color: words);
  final glyph = style.iconColor ?? style.foregroundColor ?? iconColor ?? words;
  final size = style.iconSize ?? iconSize;
  return DefaultTextStyle.merge(
    style: merged,
    child: glyph == null && size == null
        ? child
        : IconTheme.merge(
            data: IconThemeData(color: glyph, size: size),
            child: child,
          ),
  );
}

/// [child] with the [RawStyle.backgroundBuilder] and the
/// [RawStyle.foregroundBuilder] of [style].
///
/// ```dart
/// sketchLayers(layered, states, child)
/// ```
Widget sketchLayers(RawStyleOf style, Set<WidgetState> states, Widget child) {
  final under = style.backgroundBuilder;
  final over = style.foregroundBuilder;
  if (under == null && over == null) return child;
  return Builder(
    builder: (context) {
      var shown = child;
      if (under != null) {
        shown = Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(child: under(context, states, null)),
            shown,
          ],
        );
      }
      if (over != null) shown = over(context, states, shown);
      return shown;
    },
  );
}

/// [child] aligned by [RawStyle.alignment]; unchanged without one.
///
/// ```dart
/// sketchAligned(layered, label)
/// ```
Widget sketchAligned(RawStyleOf style, Widget child) {
  final at = style.alignment;
  return at == null
      ? child
      : Align(alignment: at, widthFactor: 1, heightFactor: 1, child: child);
}

/// The [RawStyle.motion] of [style] as a spring; null without one.
///
/// ```dart
/// SketchFrame(decoration: decoration, spring: sketchSpring(layered), child: label)
/// ```
({double dampingRatio, double stiffness})? sketchSpring(RawStyleOf style) {
  final motion = style.motion;
  return motion == null ? null : SketchMotion.springOf(motion);
}

/// The padding of [style], or [own] if it has none.
///
/// ```dart
/// Padding(padding: sketchPadding(layered, context, const EdgeInsets.all(16)), child: body)
/// ```
EdgeInsetsGeometry sketchPadding(
  RawStyleOf style,
  BuildContext context,
  EdgeInsetsGeometry own,
) => style.padding(Directionality.maybeOf(context) ?? TextDirection.ltr) ?? own;

/// The height of a field with its label, at the user's text size. A dialog or a
/// sheet leaves at least this much space for its content.
double sketchFieldRoom(BuildContext context) =>
    sketchGrownHeight(context, SketchTheme.of(context).fieldHeight) +
    MediaQuery.textScalerOf(context).scale(16) / 16 * 22 +
    6;

/// The height of a control that is [height] high at the normal text size, at
/// the user's text size. A field and a button side by side grow by the same
/// amount.
double sketchGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      SketchTheme.of(context).textTheme.body.copyWith(height: 2),
    );
