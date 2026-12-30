// A part's corners on ui_core's per-part override: its own step on all four,
// or the steps its style's `corners` name, drawn in the theme's corner scale,
// so they mirror in RTL and follow the theme.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'ornaments.dart';
import 'lists.dart' show LacquerListGroup;
import 'merge.dart';
import 'theme.dart';

/// The step for each corner: the one in [corners], or else [step].
RawCorners lacquerCorners(RawCorner step, RawCorners? corners) =>
    corners?.over(RawCorners.all(step)) ?? RawCorners.all(step);

/// The outline of a small component: from the [shape], [borderRadius] or
/// [corners] of its style, in this order, or else with corners of [step].
///
/// Its border is [styleSide], or else [side]. A [shape] keeps its own border
/// when [styleSide] is null.
OutlinedBorder lacquerShape(
  LacquerThemeData theme,
  RawCorner step, {
  BorderSide side = BorderSide.none,
  BorderSide? styleSide,
  RawCorners? corners,
  OutlinedBorder? shape,
  BorderRadiusGeometry? borderRadius,
}) {
  if (shape != null) {
    return styleSide == null ? shape : shape.copyWith(side: styleSide);
  }
  final edge = styleSide ?? side;
  if (borderRadius != null) {
    return RawCornerBorder(
      style: theme.shapeScheme.corners.style,
      borderRadius: borderRadius,
      side: edge,
    );
  }
  return theme.shapeScheme.corners.borderOf(
    lacquerCorners(step, corners),
    side: edge,
  );
}

/// The border for the state of a control; null when the style sets none.
///
/// It changes for an error and for a disabled control, unless the style sets
/// one for that state.
BorderSide? lacquerStateSide(
  RawStyleOf style,
  LacquerThemeData theme, {
  double fade = 0.14,
}) {
  final side = style.side;
  final error = style.states.contains(WidgetState.error);
  final disabled = style.states.contains(WidgetState.disabled);
  if (!error && !disabled) return side;
  final edge = style.sideColor;
  if (side == null && edge == null) return null;
  final rest = style.at(
    {...style.states}..removeAll({WidgetState.error, WidgetState.disabled}),
  );
  if (side != null && side != rest.side) return side;
  final rim = side ?? BorderSide(width: theme.stroke);
  if (edge != null && edge != rest.sideColor) return rim.copyWith(color: edge);
  final ordinary = side?.color ?? edge!;
  final color = error
      ? theme.colors.danger
      : Color.lerp(
          theme.colors.background,
          ordinary.withValues(alpha: 1),
          fade,
        )!.withValues(alpha: ordinary.a);
  return rim.copyWith(color: color);
}

/// How deep a corner of [step] is cut, in the theme's sizes.
double lacquerCut(LacquerThemeData theme, RawCorner step) =>
    theme.shapeScheme.corners.radius(step);

/// The outline of a card, a dialog or a sheet: [shape] as it is, or else
/// corners cut by [borderRadius], [corners] or [step], in this order.
///
/// Without [foot] the bottom corners stay square.
OutlinedBorder lacquerOutline(
  LacquerThemeData theme,
  RawCorner step, {
  RawCorners? corners,
  OutlinedBorder? shape,
  BorderRadiusGeometry? borderRadius,
  bool foot = true,
}) {
  if (shape != null) return shape;
  if (borderRadius != null) {
    return LacquerDecoBorder(
      corners: borderRadius,
      step: theme.ornament.step,
      foot: foot,
    );
  }
  final steps = lacquerCorners(step, corners);
  final scale = theme.shapeScheme.corners;
  double at(RawCorner? s) => scale.radius(s ?? step);
  final uniform =
      steps.topStart == steps.topEnd &&
      steps.topStart == steps.bottomStart &&
      steps.topStart == steps.bottomEnd;
  if (uniform) {
    return LacquerDecoBorder(
      cut: at(steps.topStart),
      step: theme.ornament.step,
      foot: foot,
    );
  }
  return LacquerDecoBorder(
    corners: BorderRadiusDirectional.only(
      topStart: Radius.circular(at(steps.topStart)),
      topEnd: Radius.circular(at(steps.topEnd)),
      bottomStart: Radius.circular(at(steps.bottomStart)),
      bottomEnd: Radius.circular(at(steps.bottomEnd)),
    ),
    step: theme.ornament.step,
    foot: foot,
  );
}

/// [style] over [themed]; null when both are.
LacquerStyle? lacquerStyleOver(LacquerStyle? style, LacquerStyle? themed) =>
    style?.merge(themed) ?? themed;

/// The height of a control at the user's text size, for one that is [height]
/// high at the normal size.
double lacquerGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      LacquerTheme.of(context).textTheme.body,
    );

/// The size limits from [style], or else the ones given here.
///
/// ```dart
/// ConstrainedBox(constraints: lacquerConstraints(RawStyleOf([style], const {}), minHeight: 44), child: row)
/// ```
BoxConstraints lacquerConstraints(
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
  // The part's own least yields to a maximumSize under it, as Material's
  // parts cap at theirs.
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

/// [child] with the limits of [lacquerConstraints].
///
/// ```dart
/// lacquerSized(RawStyleOf([style], const {}), chart)
/// ```
Widget lacquerSized(RawStyleOf style, Widget child) =>
    style.fixedSize == null &&
        style.minimumSize == null &&
        style.maximumSize == null
    ? child
    : ConstrainedBox(constraints: lacquerConstraints(style), child: child);

/// The size of a surface: [own], unless [style] sets another.
///
/// ```dart
/// lacquerSizeOf(RawStyleOf([style], const {}), const Size.square(22))
/// ```
Size lacquerSizeOf(RawStyleOf style, Size own) {
  final fixed = style.fixedSize;
  final least = style.minimumSize;
  final most = style.maximumSize;
  double side(double own, double? f, double? lo, double? hi) {
    var v = f != null && f.isFinite ? f : own;
    if (lo != null) v = math.max(v, lo);
    if (hi != null) v = math.min(v, hi);
    return v;
  }

  return Size(
    side(own.width, fixed?.width, least?.width, most?.width),
    side(own.height, fixed?.height, least?.height, most?.height),
  );
}

/// The area [by] inside [outline], with corners that fit it.
///
/// ```dart
/// lacquerInside(const StadiumBorder(), const Rect.fromLTWH(0, 0, 50, 28), 1.5)
/// ```
Path lacquerInside(
  ShapeBorder outline,
  Rect rect,
  double by, {
  TextDirection? textDirection,
}) {
  if (RawCornerBorder.maybeFrom(outline) case final round?) {
    return round
        .inset(EdgeInsets.all(by))
        .getOuterPath(rect.deflate(by), textDirection: textDirection);
  }
  if (outline is OutlinedBorder) {
    return outline
        .copyWith(side: BorderSide(width: by))
        .getInnerPath(rect, textDirection: textDirection);
  }
  return outline.getOuterPath(rect.deflate(by), textDirection: textDirection);
}

/// A component's shadows: the style's `shadows`, or else [own] times the
/// style's `depth` (0 is flat, 1 as it is).
///
/// ```dart
/// lacquerShadows(RawStyleOf([style], const {}), const [BoxShadow(blurRadius: 18)])
/// ```
List<BoxShadow> lacquerShadows(RawStyleOf style, List<BoxShadow> own) {
  if (style.shadows case final given?) return given;
  final d = style.depth;
  if (d == null || d == 1) return own;
  if (d <= 0) return const [];
  return [for (final s in own) s.scale(d)];
}

/// [child] with room around it for a finger, when [style] sets its size.
///
/// ```dart
/// lacquerTarget(RawStyleOf([style], states), row)
/// ```
Widget lacquerTarget(RawStyleOf style, Widget child) =>
    style.fixedSize == null && style.maximumSize == null
    ? child
    : RawTapTargetPadding(child: child);

/// Tells the components in it that their container draws the outline, so they
/// don't draw their own.
///
/// [LacquerListGroup] does it for its rows; put one round the rows of a
/// container of your own. An outline in a component's own `style` is still
/// drawn, and [LacquerMerge.separate] keeps the others too.
///
/// ```dart
/// LacquerNest(child: LacquerListTile(title: const Text('Ink'), onTap: () {}))
/// ```
class LacquerNest extends InheritedWidget {
  /// [child] in a container that draws the outline.
  const LacquerNest({super.key, required super.child});

  /// The nearest one above [context], or null.
  static LacquerNest? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LacquerNest>();

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LacquerNest>() != null;

  @override
  bool updateShouldNotify(LacquerNest oldWidget) => false;
}

/// The style that a component takes its outline from: [own] in a [LacquerNest],
/// or else [layered].
///
/// ```dart
/// lacquerOutlineStyle(context, layered, RawStyleOf([style], states))
/// ```
RawStyleOf lacquerOutlineStyle(
  BuildContext context,
  RawStyleOf layered,
  RawStyleOf own,
) => LacquerNest.of(context) ? own : layered;

/// Clips to the area inside a border. See [lacquerInside].
class LacquerInsideClipper extends CustomClipper<Path> {
  /// Clips to the area [by] inside [outline].
  const LacquerInsideClipper(this.outline, this.by, this.direction);

  /// The outline of the component.
  final ShapeBorder outline;

  /// The width of the border.
  final double by;

  /// The text direction, which decides the start and end corners.
  final TextDirection direction;

  @override
  Path getClip(Size size) =>
      lacquerInside(outline, Offset.zero & size, by, textDirection: direction);

  @override
  bool shouldReclip(LacquerInsideClipper oldClipper) =>
      oldClipper.outline != outline ||
      oldClipper.by != by ||
      oldClipper.direction != direction;
}
