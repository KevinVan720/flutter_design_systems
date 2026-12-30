// What a style gives a Carbon part, slot by slot: its box's size, its
// outline and line, its words and glyphs, the layers an app draws under and
// over it, its cursor, its target and its motion. Each helper leaves a part
// untouched by a style exactly as it was.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../layer.dart';
import '../theme.dart';

/// The mouse cursor of something that can be pressed: the first [RawStyle.mouseCursor] in [layers], otherwise a hand,
/// or a "not allowed" sign when it is disabled.
///
/// ```dart
/// RawButton(mouseCursor: carbonCursor([style, theme.cardStyle]), onPressed: open, builder: build)
/// ```
MouseCursor? carbonCursor(List<RawStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) =>
          RawStyleOf(layers, states).mouseCursor ??
          (states.contains(WidgetState.disabled)
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click),
    );

/// The mouse cursor of something that is dragged, such as a slider: the first [RawStyle.mouseCursor] in [layers],
/// otherwise a closed hand while [dragging], a "not allowed" sign when it isn't [enabled], and [idle] for the rest.
///
/// ```dart
/// MouseRegion(cursor: carbonDragCursor(layers, enabled: on, dragging: held, idle: SystemMouseCursors.click))
/// ```
MouseCursor carbonDragCursor(
  List<RawStyle?> layers, {
  required bool enabled,
  required bool dragging,
  required MouseCursor idle,
}) {
  final states = <WidgetState>{
    if (!enabled) WidgetState.disabled,
    if (enabled && dragging) WidgetState.dragged,
  };
  final own = RawStyleOf(layers, states).mouseCursor;
  if (own != null) {
    return WidgetStateProperty.resolveAs<MouseCursor>(own, states);
  }
  return !enabled
      ? SystemMouseCursors.forbidden
      : dragging
      ? SystemMouseCursors.grabbing
      : idle;
}

/// The sizes in [style] as constraints. `fixedSize` wins over `minimumSize` and `maximumSize`; where the style has
/// none, the given sizes count.
///
/// ```dart
/// ConstrainedBox(constraints: carbonConstraints(RawStyleOf([style], const {}), minHeight: 44), child: row)
/// ```
BoxConstraints carbonConstraints(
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

/// [width] at the current text size: twice as much when the text is twice as large.
///
/// ```dart
/// ConstrainedBox(constraints: BoxConstraints(maxWidth: carbonRem(context, 208)), child: words)
/// ```
double carbonRem(BuildContext context, double width) =>
    width * MediaQuery.textScalerOf(context).scale(16) / 16;

/// [child] within [carbonConstraints].
///
/// ```dart
/// carbonSized(RawStyleOf([style], states), box, minHeight: 40)
/// ```
Widget carbonSized(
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
        constraints: carbonConstraints(
          style,
          minWidth: minWidth,
          minHeight: minHeight,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        ),
        child: child,
      );

/// The size of something drawn, such as a checkbox: [own], unless [style] has a `fixedSize`, and within its
/// `minimumSize` and `maximumSize`. Set [least] to false to leave the `minimumSize` out.
///
/// ```dart
/// carbonIndicatorSize(RawStyleOf([style], states), const Size.square(22))
/// ```
Size carbonIndicatorSize(RawStyleOf style, Size own, {bool least = true}) {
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

/// [decoration] for something [inset] inside it, with smaller corners that stay concentric.
CarbonDecoration carbonNested(
  CarbonDecoration decoration,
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

/// Clips to the outline of a [CarbonDecoration].
class CarbonDecorationClipper extends CustomClipper<Path> {
  /// Clips to the outline of [decoration].
  const CarbonDecorationClipper(this.decoration, this.direction);

  /// What it takes the outline from.
  final CarbonDecoration decoration;

  /// The reading direction, for corners at the start and end.
  final TextDirection direction;

  @override
  Path getClip(Size size) =>
      carbonDecorationOutline(decoration, Offset.zero & size, direction);

  @override
  bool shouldReclip(CarbonDecorationClipper old) =>
      old.decoration != decoration || old.direction != direction;
}

/// [child] with room around it for a finger, from the [RawTapTargets] at this place. [RawStyle.tapTargetSize] can only
/// make it larger.
///
/// ```dart
/// carbonTarget(RawStyleOf([style], states), box)
/// ```
Widget carbonTarget(RawStyleOf style, Widget child, {bool always = false}) {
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
/// carbonShaped(RawStyleOf([style, theme.cardStyle], const {}))
/// ```
bool carbonShaped(RawStyleOf style) =>
    style.shape != null || style.borderRadius != null || style.corners != null;

/// The states whose line colour a style only replaces when it names them.
const Set<WidgetState> _ownLineStates = {
  WidgetState.error,
  WidgetState.disabled,
};

/// The colour of a line: from [style], or [own] when it has none. With an error or when disabled it stays [own], unless
/// the style has a colour for that state.
///
/// ```dart
/// carbonLineColor(RawStyleOf([style], {WidgetState.error}), c.supportError)
/// ```
Color? carbonLineColor(RawStyleOf style, Color? own) {
  final side = style.side;
  final held = style.states.intersection(_ownLineStates);
  if (held.isEmpty) return side?.color ?? style.sideColor ?? own;
  final calm = style.at(style.states.difference(held));
  if (side != null && side.color != calm.side?.color) return side.color;
  final edge = style.sideColor;
  if (edge != null && edge != calm.sideColor) return edge;
  return own;
}

/// [own] with what [style] sets: background, border, shape and shadows. [corners] and [size] are the component's own,
/// for the theme's scale.
///
/// ```dart
/// carbonStyledDecoration(theme, layered, CarbonDecoration(fill: c.layer02, edge: c.borderStrong01), corners: const RawCorners.all(RawCorner.medium))
/// ```
CarbonDecoration carbonStyledDecoration(
  CarbonThemeData theme,
  RawStyleOf style,
  CarbonDecoration own, {
  RawCorners? corners,
  Size size = const Size(120, 48),
}) {
  final side = style.side;
  final none = side != null && side.style == BorderStyle.none;
  final shape = style.shape;
  final radius = style.borderRadius;
  final steps = style.corners;
  return CarbonDecoration(
    fill: style.backgroundColor ?? own.fill,
    edge: none ? null : carbonLineColor(style, own.edge),
    stroke: none ? own.stroke : side?.width ?? own.stroke,
    overlayColor: own.overlayColor,
    rules: own.edge != null
        ? own.rules
        : [
            if (!none)
              for (final r in own.rules)
                CarbonLine(
                  side: r.side,
                  color: carbonLineColor(style, r.color) ?? r.color,
                  width: side?.width ?? r.width,
                  inset: r.inset,
                  offset: r.offset,
                ),
          ],
    round: shape == null && radius == null && steps == null && own.round,
    radii:
        radius ??
        (steps == null
            ? own.radii
            : theme.radiiFor(corners ?? steps, size, override: steps)),
    shape: shape ?? own.shape,
    shadows: style.shadows ?? own.shadows,
  );
}

/// [own] with only the shape and the shadows of [style], and not its background and border.
CarbonDecoration carbonOutline(
  CarbonThemeData theme,
  RawStyleOf style,
  CarbonDecoration own, {
  RawCorners? corners,
  Size size = const Size(120, 48),
}) {
  final shape = style.shape;
  final radius = style.borderRadius;
  final steps = style.corners;
  return CarbonDecoration(
    fill: own.fill,
    edge: own.edge,
    stroke: own.stroke,
    overlayColor: own.overlayColor,
    rules: own.rules,
    round: shape == null && radius == null && steps == null && own.round,
    radii:
        radius ??
        (steps == null
            ? own.radii
            : theme.radiiFor(corners ?? steps, size, override: steps)),
    shape: shape ?? own.shape,
    shadows: style.shadows ?? own.shadows,
  );
}

/// Gives [child] the text style, the icon size and the colours of [style], or the given ones where it has none.
///
/// ```dart
/// carbonContent(layered, text: theme.textTheme.body01, foreground: c.textPrimary, iconSize: 18, child: row)
/// ```
Widget carbonContent(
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

/// [child] with the [RawStyle.backgroundBuilder] and [RawStyle.foregroundBuilder] of [style].
///
/// ```dart
/// carbonLayers(layered, states, box)
/// ```
Widget carbonLayers(RawStyleOf style, Set<WidgetState> states, Widget child) {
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
/// carbonAligned(layered, label)
/// ```
Widget carbonAligned(RawStyleOf style, Widget child) {
  final at = style.alignment;
  return at == null
      ? child
      : Align(alignment: at, widthFactor: 1, heightFactor: 1, child: child);
}

/// The [RawStyle.motion] of [style] as a spring; null without one.
///
/// ```dart
/// CarbonFrame(decoration: decoration, spring: carbonSpring(layered), child: label)
/// ```
({double dampingRatio, double stiffness})? carbonSpring(RawStyleOf style) {
  final motion = style.motion;
  return motion == null ? null : CarbonMotion.springOf(motion);
}

/// The padding of [style], or [own] without one.
///
/// ```dart
/// Padding(padding: carbonPadding(layered, context, const EdgeInsets.all(16)), child: body)
/// ```
EdgeInsetsGeometry carbonPadding(
  RawStyleOf style,
  BuildContext context,
  EdgeInsetsGeometry own,
) => style.padding(Directionality.maybeOf(context) ?? TextDirection.ltr) ?? own;

/// The height of a control at the current text size, [height] at the normal one. A button and a field side by side stay
/// equally high.
double carbonGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      CarbonTheme.of(context).textTheme.bodyCompact01,
    );
