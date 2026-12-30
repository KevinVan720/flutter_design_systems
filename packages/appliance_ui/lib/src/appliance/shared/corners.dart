/// The corners of components: from the shape in a style, and for the buttons in
/// a group.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../lists.dart' show ApplianceListGroup;
import '../material.dart';
import '../merge.dart';
import '../theme.dart';

/// The radii of [shape], when it is a rounded rectangle, a stadium or a circle;
/// null for any other, as a bevelled one.
BorderRadiusGeometry? applianceRadiiOf(ShapeBorder? shape) => switch (shape) {
  StadiumBorder() || CircleBorder() => _full,
  // A rounded corner border; a bevelled or notched one is moulded along its
  // path (`ApplianceSurfaceDecoration.shape`).
  RawCornerBorder(
    style: RawCornerStyle.round || RawCornerStyle.continuous,
    styles: null,
    full: true,
    :final maxRadius,
  ) =>
    maxRadius == null ? _full : BorderRadius.all(Radius.circular(maxRadius)),
  RawCornerBorder(
    style: RawCornerStyle.round || RawCornerStyle.continuous,
    styles: null,
    :final borderRadius,
  ) =>
    borderRadius,
  RoundedRectangleBorder(:final borderRadius) => borderRadius,
  ContinuousRectangleBorder(:final borderRadius) => borderRadius,
  _ => null,
};

const _full = BorderRadius.all(Radius.circular(double.infinity));

/// The radius of a small surface, as a row of a table: [own], but no larger
/// than that of a small button.
double applianceTightCorner(ApplianceThemeData theme, double own) =>
    math.min(own, theme.radiusSmallKey);

/// The outer corners that [frame] gives a component made of several buttons, or
/// null when it gives none. Its `shape` comes before `borderRadius` and
/// `corners`.
BorderRadiusDirectional? applianceOuterCorners(
  ApplianceThemeData theme,
  RawStyleOf frame,
  double radius,
  TextDirection direction,
) {
  final radii = applianceRadiiOf(frame.shape) ?? frame.borderRadius;
  if (radii != null) return _directional(radii, direction);
  final corners = frame.corners;
  if (corners == null) return null;
  final face = ApplianceSurfaceDecoration(
    top: const Color(0x00000000),
    bottom: const Color(0x00000000),
    radius: BorderRadius.circular(radius),
    corners: corners,
  ).resolveCorners(theme, direction);
  return _directional(face.borderRadius!, direction);
}

/// The corners of a surface that stands [inset] inside another with the corners
/// [outer], so that both curves run in parallel. No radius is larger than
/// [most].
BorderRadiusDirectional applianceNestedCorners(
  BorderRadiusDirectional outer, {
  required double inset,
  double? most,
}) {
  final hi = most == null ? double.infinity : math.max(0.0, most);
  Radius less(Radius r) => Radius.elliptical(
    (r.x - inset).clamp(0.0, hi),
    (r.y - inset).clamp(0.0, hi),
  );
  return BorderRadiusDirectional.only(
    topStart: less(outer.topStart),
    bottomStart: less(outer.bottomStart),
    topEnd: less(outer.topEnd),
    bottomEnd: less(outer.bottomEnd),
  );
}

/// The kinds of components whose corners follow those of their group.
enum ApplianceNested {
  /// [ApplianceListTile]s in an [ApplianceListGroup].
  listRow,

  /// [ApplianceMenuRow]s on an [ApplianceMenuPlate].
  menuRow,

  /// Buttons in an [ApplianceToolbar].
  key,
}

/// Tells the rows or buttons in a group its outer corners, so that theirs
/// follow them. Appliance's groups do it by themselves; use it for a group of
/// your own.
///
/// A component with a `shape` or corners in its own `style` keeps those, and
/// [ApplianceMerge] can turn it off.
///
/// ```dart
/// ApplianceNest(
///   fills: ApplianceNested.listRow,
///   outer: const BorderRadiusDirectional.all(Radius.circular(20)),
///   child: ApplianceListTile(title: const Text('Timer'), onTap: () {}),
/// )
/// ```
class ApplianceNest extends InheritedWidget {
  /// A group with the corners [outer], whose components stand [inset] inside
  /// its edge.
  const ApplianceNest({
    super.key,
    required this.fills,
    required this.outer,
    this.inset = 0,
    required super.child,
  });

  /// The kind of component in the group.
  final ApplianceNested fills;

  /// The outer corners of the group, when a style gives them; null for those of
  /// the theme.
  final BorderRadiusDirectional? outer;

  /// The space between the edge of the group and its components.
  final double inset;

  /// The nearest group round [context] for [fills]; null when there is none.
  static ApplianceNest? maybeOf(BuildContext context, ApplianceNested fills) {
    final nest = context.dependOnInheritedWidgetOfExactType<ApplianceNest>();
    return nest?.fills == fills ? nest : null;
  }

  @override
  bool updateShouldNotify(ApplianceNest oldWidget) =>
      oldWidget.fills != fills ||
      oldWidget.outer != outer ||
      oldWidget.inset != inset;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ApplianceNested>('fills', fills))
      ..add(
        DiagnosticsProperty<BorderRadiusDirectional>(
          'outer',
          outer,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('inset', inset, defaultValue: 0));
  }
}

/// [decoration] with the values of [layered], and in a group of the kind [fill]
/// with corners that follow those of the group. Corners in [own], the `style`
/// of the component itself, come before them, and [ApplianceMerge.separate]
/// keeps those of [layered].
ApplianceSurfaceDecoration applianceNestedDecoration(
  BuildContext context,
  ApplianceNested fill,
  RawStyleOf layered,
  ApplianceSurfaceDecoration decoration, {
  RawStyle? own,
  Set<WidgetState> states = const {},
  double inset = 0,
  Type? kind,
}) {
  final colors = ApplianceTheme.of(context).colors;
  final nest = ApplianceNest.maybeOf(context, fill);
  if (nest == null ||
      ApplianceMerge.resolve(context, kind: kind) == ApplianceMerge.separate) {
    return layered.on(decoration, colors: colors);
  }
  final mine = RawStyleOf([own], states);
  if (mine.shape != null || mine.borderRadius != null || mine.corners != null) {
    return layered.on(decoration, colors: colors);
  }
  final drawn = layered.on(decoration, corners: false, colors: colors);
  final outer = nest.outer;
  return outer == null
      ? drawn
      : drawn.copyWith(
          borderRadius: applianceNestedCorners(
            outer,
            inset: nest.inset + inset,
          ),
        );
}

/// Clips what stands [inset] inside a surface, as an image in a frame, to
/// corners that follow [outer]; null when an app gave no corners of its own.
CustomClipper<RRect>? applianceWindowClip(
  BorderRadiusDirectional? outer,
  double inner, {
  required double inset,
  required TextDirection direction,
}) => outer == null
    ? null
    : ApplianceCornerClipper(
        applianceNestedCorners(outer, inset: inset),
        direction,
      );

/// [decoration] with only the corners of [look].
ApplianceSurfaceDecoration applianceCornersOn(
  ApplianceSurfaceDecoration decoration,
  RawStyleOf look,
) => decoration.copyWith(
  corners: look.corners,
  borderRadius: applianceRadiiOf(look.shape) ?? look.borderRadius,
);

/// A rounded rectangle with [radii], none of which is larger than half of the
/// shorter side, and a border.
class ApplianceCornerShape extends ShapeBorder {
  /// A shape with [radii].
  const ApplianceCornerShape(this.radii, {this.side = BorderSide.none});

  /// The corners.
  final BorderRadiusGeometry radii;

  /// The border, inside the edge; none by default.
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(applianceCornerRect(rect, radii, textDirection));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(applianceCornerRect(rect, radii, textDirection));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawRRect(
      applianceCornerRect(rect, radii, textDirection).deflate(side.width / 2),
      side.toPaint(),
    );
  }

  @override
  ShapeBorder scale(double t) =>
      ApplianceCornerShape(radii * t, side: side.scale(t));

  @override
  bool operator ==(Object other) =>
      other is ApplianceCornerShape &&
      other.radii == radii &&
      other.side == side;

  @override
  int get hashCode => Object.hash(radii, side);
}

/// [rect] with [radii], each at most half of the shorter side.
RRect applianceCornerRect(
  Rect rect,
  BorderRadiusGeometry radii,
  TextDirection? direction,
) {
  final r = radii.resolve(direction ?? TextDirection.ltr);
  final most = rect.shortestSide / 2;
  Radius held(Radius c) =>
      Radius.elliptical(c.x.clamp(0, most), c.y.clamp(0, most));
  return RRect.fromRectAndCorners(
    rect,
    topLeft: held(r.topLeft),
    topRight: held(r.topRight),
    bottomLeft: held(r.bottomLeft),
    bottomRight: held(r.bottomRight),
  );
}

/// A shadow and a [color] with the corners [radii], or [own] when that is null.
Decoration applianceShadowed({
  required BorderRadiusGeometry? radii,
  required BorderRadiusGeometry own,
  Color? color,
  required List<BoxShadow> shadows,
}) => radii == null
    ? RawBoxDecoration(color: color, borderRadius: own, boxShadow: shadows)
    : RawShapeDecoration(
        color: color,
        shape: ApplianceCornerShape(radii),
        shadows: shadows,
      );

/// Clips the content of a component to the corners [radii].
class ApplianceCornerClipper extends CustomClipper<RRect> {
  /// A clip to [radii].
  ApplianceCornerClipper(this.radii, this.direction);

  /// The corners.
  final BorderRadiusGeometry radii;

  /// The direction of the text.
  final TextDirection direction;

  @override
  RRect getClip(Size size) =>
      applianceCornerRect(Offset.zero & size, radii, direction);

  @override
  bool shouldReclip(ApplianceCornerClipper oldClipper) =>
      oldClipper.radii != radii || oldClipper.direction != direction;
}

BorderRadiusDirectional _directional(
  BorderRadiusGeometry radii,
  TextDirection direction,
) {
  if (radii is BorderRadiusDirectional) return radii;
  final r = radii.resolve(direction);
  final ltr = direction == TextDirection.ltr;
  return BorderRadiusDirectional.only(
    topStart: ltr ? r.topLeft : r.topRight,
    topEnd: ltr ? r.topRight : r.topLeft,
    bottomStart: ltr ? r.bottomLeft : r.bottomRight,
    bottomEnd: ltr ? r.bottomRight : r.bottomLeft,
  );
}
