/// The corners, the sizes and the depth of a component, from its style and the
/// theme.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../merge.dart';
import '../surface.dart';
import '../theme.dart';
import 'plain_corners.dart';

/// A corner radius between two steps of the theme. [radius] is for the default
/// theme; with rounder or squarer corners it changes as much as those of a
/// button do.
double clayCornerBetween(ClayThemeData theme, double radius) =>
    radius * theme.shapeScheme.corners.medium / 16;

/// The corner radius for round ends, on a component that is twice [half] high.
/// A theme can limit it with [RawCornerScale.fullMaxRadius].
double clayRoundEnd(ClayThemeData theme, double half) =>
    math.min(half, theme.shapeScheme.corners.fullMaxRadius ?? half);

/// A corner radius that isn't a step of the theme: [radius], or less in a theme
/// that limits round ends.
double clayHeldCorner(ClayThemeData theme, double radius) =>
    radius *
    clayRoundEnd(theme, theme.controlHeight / 2) /
    (theme.controlHeight / 2);

/// The corner radius of a component whose usual corners are the step [base], or
/// [own]. The `shape`, the `borderRadius` and the `corners` of its style come
/// first, in this order, if all four corners are the same. [alwaysRound] is for
/// what stays round in every theme, such as a switch.
double clayCornerRadius(
  ClayThemeData theme,
  RawStyleOf layered,
  RawCorner base, {
  double? own,
  bool alwaysRound = false,
}) {
  final scale = theme.shapeScheme.corners;
  final most = alwaysRound
      ? double.infinity
      : scale.fullMaxRadius ?? double.infinity;
  final mine = base == RawCorner.full
      ? math.min(own ?? double.infinity, most)
      : own ?? scale.radius(base);
  final shape = layered.shape;
  if (shape != null) return clayRadiusOf(shape, mine);
  final given = layered.borderRadius;
  if (given != null) return clayOneRadius(given) ?? mine;
  final corners = layered.corners;
  if (corners == null) return mine;
  final steps = {
    corners.topStart,
    corners.topEnd,
    corners.bottomStart,
    corners.bottomEnd,
  };
  if (steps.length != 1) return mine;
  final step = steps.single;
  if (step == null || step == base) return mine;
  return step == RawCorner.full ? most : scale.radius(step);
}

/// The outline of a component whose style has a shape that one corner radius
/// can't describe, such as corners that differ. Null if [clayCornerRadius] is
/// enough.
OutlinedBorder? clayCornerShape(
  ClayThemeData theme,
  RawStyleOf layered,
  RawCorner base, {
  double? own,
}) {
  final shape = layered.shape;
  if (shape != null) return clayOwnCorner(shape) ? null : shape;
  final given = layered.borderRadius;
  if (given != null) {
    return clayOneRadius(given) == null ? clayCornerBorder(given) : null;
  }
  final corners = layered.corners;
  if (corners == null) return null;
  final steps = {
    corners.topStart,
    corners.topEnd,
    corners.bottomStart,
    corners.bottomEnd,
  };
  if (steps.length == 1) return null;
  final scale = theme.shapeScheme.corners;
  final mine = own ?? scale.radius(base);
  Radius r(RawCorner? step) => Radius.circular(switch (step) {
    null => mine,
    RawCorner.full => scale.fullMaxRadius ?? double.infinity,
    _ => scale.radius(step),
  });
  return clayCornerBorder(
    BorderRadiusDirectional.only(
      topStart: r(corners.topStart),
      topEnd: r(corners.topEnd),
      bottomStart: r(corners.bottomStart),
      bottomEnd: r(corners.bottomEnd),
    ),
  );
}

/// The one radius of all corners of [radius], or null if they differ.
double? clayOneRadius(BorderRadiusGeometry radius) {
  final r = radius.resolve(TextDirection.ltr);
  final one =
      r.topLeft.x == r.topLeft.y &&
      r.topLeft == r.topRight &&
      r.topLeft == r.bottomLeft &&
      r.topLeft == r.bottomRight;
  return one ? r.topLeft.x : null;
}

/// Whether [shape] has Claymorphism's usual corners, so that a radius is enough
/// to draw it.
bool clayOwnCorner(OutlinedBorder shape) => switch (shape) {
  StadiumBorder() => true,
  RoundedSuperellipseBorder(:final borderRadius) => () {
    final r = borderRadius.resolve(TextDirection.ltr);
    return r.topLeft.x == r.topLeft.y &&
        r.topLeft == r.topRight &&
        r.topLeft == r.bottomLeft &&
        r.topLeft == r.bottomRight;
  }(),
  _ => false,
};

/// The outline from a component's style; null uses that of the theme,
/// [ClayThemeData.edge].
BorderSide? claySideOf(RawStyleOf layered) {
  final side = layered.side;
  if (side != null) return side;
  final own = layered.shape?.side;
  return own == null || own.style == BorderStyle.none ? null : own;
}

/// The outline that a style sets for an error or for a disabled component; null
/// if it sets none.
BorderSide? claySignalSide(
  RawStyleOf style,
  ClayThemeData theme, {
  Color? background,
}) {
  final error = style.states.contains(WidgetState.error);
  final disabled = style.states.contains(WidgetState.disabled);
  if (!error && !disabled) return null;
  final side = claySideOf(style);
  final edge = style.sideColor;
  final global = theme.edge.style == BorderStyle.none ? null : theme.edge;
  if (side == null && edge == null && global == null) return null;
  final stroke = side ?? global ?? BorderSide(width: error ? 2 : 1);
  final rest = style.at(
    style.states.difference(const {WidgetState.error, WidgetState.disabled}),
  );
  if (side != null && side.color != claySideOf(rest)?.color) return side;
  if (edge != null && edge != rest.sideColor) {
    return stroke.copyWith(color: edge);
  }
  final ordinary = side?.color ?? edge ?? stroke.color;
  // A disabled well retains forty percent of its relief.
  if (error) return stroke.copyWith(color: theme.colors.danger);
  // A saturated slab uses the page ground for the mix, so its fill cannot
  // make the disabled action stronger than an enabled neighbour.
  final faint = background == null
      ? ordinary.withValues(alpha: ordinary.a * .4)
      : Color.lerp(
          background,
          ordinary.withValues(alpha: 1),
          .4,
        )!.withValues(alpha: ordinary.a);
  return stroke.copyWith(color: faint);
}

/// [decoration] with the outline from [claySignalSide], for a button inside a
/// component.
ClaySurfaceDecoration claySignalDecoration(
  ClaySurfaceDecoration decoration,
  ClayThemeData theme,
  RawStyleOf style, {
  Color? background,
}) {
  final side = claySignalSide(style, theme, background: background);
  return side == null ? decoration : decoration.copyWith(side: side);
}

/// [decoration] with the corners, the outline, the depth and the shadows of a
/// style.
ClaySurfaceDecoration clayStyledDecoration(
  ClaySurfaceDecoration decoration,
  ClayThemeData theme,
  RawStyleOf layered,
  RawCorner base, {
  double? own,
  bool alwaysRound = false,
}) {
  final mine = own ?? decoration.radius;
  final radius = clayCornerRadius(
    theme,
    layered,
    base,
    own: mine,
    alwaysRound: alwaysRound,
  );
  final shape = clayCornerShape(theme, layered, base, own: mine);
  final signal = claySignalSide(layered, theme);
  final side = signal ?? claySideOf(layered);
  final depth = layered.depth;
  final shadows = layered.shadows;
  if (shape == null &&
      side == null &&
      depth == null &&
      shadows == null &&
      radius == decoration.radius) {
    return decoration;
  }
  final styled = decoration.copyWith(
    radius: radius,
    shape: shape,
    side: side,
    // An app's error side stands for the error's band; focused, the band
    // is the focus's and stays.
    focusColor:
        signal != null &&
            layered.states.contains(WidgetState.error) &&
            !layered.states.contains(WidgetState.focused)
        ? const Color(0x00000000)
        : null,
    shadows: shadows,
  );
  return depth == null ? styled : clayAtDepth(styled, depth);
}

/// [decoration] at another depth: 0 is flat, 1 is the default, 2 is twice as
/// high, and below 0 it is recessed.
///
/// ```dart
/// clayAtDepth(ClaySurfaceDecoration.raised(ClayTheme.of(context).colors), 0.5)
/// ```
ClaySurfaceDecoration clayAtDepth(
  ClaySurfaceDecoration decoration,
  double depth,
) {
  final k = depth.abs();
  return decoration.copyWith(
    elevation: decoration.elevation * depth,
    lightOpacity: decoration.lightOpacity * k,
    shadeOpacity: decoration.shadeOpacity * k,
    shadowOpacity: decoration.shadowOpacity * k,
  );
}

/// The mouse cursor from the styles in [layers]; null if none of them sets one.
MouseCursor? clayCursor(List<RawStyle?> layers) {
  if (layers.every((s) => s?.mouseCursor == null)) return null;
  return WidgetStateMouseCursor.resolveWith(
    (states) =>
        RawStyleOf(layers, states).mouseCursor ??
        (states.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click),
  );
}

/// The size limits of a component from its style. [minimum] is its usual
/// smallest size; a `minimumSize` replaces it, and a `fixedSize` can be
/// smaller.
BoxConstraints clayBox(RawStyleOf layered, Size minimum) {
  final most = layered.maximumSize ?? Size.infinite;
  var box = BoxConstraints(
    minWidth: minimum.width,
    minHeight: minimum.height,
    maxWidth: math.max(minimum.width, most.width),
    maxHeight: math.max(minimum.height, most.height),
  );
  final fixed = layered.fixedSize;
  if (fixed != null) {
    final least = layered.minimumSize ?? Size.zero;
    final size = BoxConstraints(
      minWidth: least.width,
      minHeight: least.height,
      maxWidth: math.max(least.width, most.width),
      maxHeight: math.max(least.height, most.height),
    ).constrain(fixed);
    if (fixed.width.isFinite) {
      box = box.copyWith(minWidth: size.width, maxWidth: size.width);
    }
    if (fixed.height.isFinite) {
      box = box.copyWith(minHeight: size.height, maxHeight: size.height);
    }
  }
  return box;
}

/// Whether the style gives a component corners or a shape of its own.
bool clayOutlines(RawStyleOf layered) =>
    layered.shape != null ||
    layered.borderRadius != null ||
    layered.corners != null;

/// [decoration] inside [outer], with a space of [inset] between them. Its
/// corners are smaller by that space, so that they fit those of [outer].
ClaySurfaceDecoration clayNestedIn(
  ClaySurfaceDecoration decoration,
  ClaySurfaceDecoration outer,
  EdgeInsets inset,
) {
  final least = math.min(
    math.min(inset.left, inset.right),
    math.min(inset.top, inset.bottom),
  );
  final shape = outer.shape;
  return decoration.copyWith(
    radius: math.max(0.0, outer.radius - least),
    shape:
        decoration.shape ??
        (shape == null
            ? null
            : RawCornerBorder.maybeFrom(shape)?.inset(inset) ?? shape),
  );
}

/// [decoration] with the depth and the shadows of a style, but not its corners.
ClaySurfaceDecoration clayReliefOf(
  ClaySurfaceDecoration decoration,
  RawStyleOf layered,
) {
  final depth = layered.depth;
  final shadows = layered.shadows;
  final shadowed = shadows == null
      ? decoration
      : decoration.copyWith(shadows: shadows);
  return depth == null ? shadowed : clayAtDepth(shadowed, depth);
}

/// The space between the edge of a card with corners of [radius] and the
/// surface of a selected or pressed row that is [height] high. It is larger
/// with rounder corners.
double clayPlateInset(double radius, double height) => math.min(
  ClaySpacing.medium,
  math.max(
    ClaySpacing.tight,
    (radius - height / 2) * (math.sqrt2 - 1) + _cornerRoom,
  ),
);

/// The corner radius of a panel, such as a menu, whose rows are [height] high
/// and [inset] from its edge: [radius], or less if the rows couldn't fit such
/// corners.
double clayPanelRadius(
  double radius, {
  required double height,
  required double inset,
}) {
  final end = height / 2;
  final most =
      ((inset + end) * math.sqrt2 - end - _cornerRoom) / (math.sqrt2 - 1);
  return math.min(radius, math.max(most, inset));
}

// What stays between a corner and the plate in it, where they are nearest.
const double _cornerRoom = 2;

/// The [height] of a control in the user's text size. It grows as much as a
/// field does, so that both stay as high as each other in a row.
double clayGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      ClayTheme.of(context).textTheme.body,
    );

/// Gives [child] an area to press that is large enough for a finger or a mouse,
/// or as large as the `tapTargetSize` of its style if that is larger.
Widget clayTapTarget(
  BuildContext context,
  RawStyleOf? layered, {
  AlignmentGeometry alignment = AlignmentDirectional.center,
  required Widget child,
}) {
  final asked = layered?.tapTargetSize;
  if (asked == null) {
    return RawTapTargetPadding(alignment: alignment, child: child);
  }
  final floor = RawTapTargets.of(context).sizeOn();
  return RawTapTargetPadding(
    minSize: Size(
      math.max(asked.width, floor.width),
      math.max(asked.height, floor.height),
    ),
    alignment: alignment,
    child: child,
  );
}

/// The sizes in a component's style, used as in Material's buttons.
extension ClayStyleSizes on RawStyleOf {
  /// The size of a component that is [base] by default.
  Size sizeOf(Size base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    double side(double base, double? fixed, double? min, double? max) {
      final v = fixed != null && fixed.isFinite ? fixed : base;
      final hi = max ?? double.infinity;
      final lo = math.min(min ?? 0, hi);
      return v.clamp(lo, hi);
    }

    return Size(
      side(base.width, fixed?.width, min?.width, max?.width),
      side(base.height, fixed?.height, min?.height, max?.height),
    );
  }

  /// The width and height of a square component that is [base] by default.
  double squareOf(double base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    final asked = fixed == null
        ? double.infinity
        : math.min(
            fixed.width.isFinite ? fixed.width : double.infinity,
            fixed.height.isFinite ? fixed.height : double.infinity,
          );
    final hi = max == null ? double.infinity : max.shortestSide;
    final lo = math.min(min == null ? 0.0 : min.longestSide, hi);
    return (asked.isFinite ? asked : base).clamp(lo, hi);
  }

  /// The size limits of a component that has [base] by default.
  BoxConstraints boxOf(BoxConstraints base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    var box = BoxConstraints(
      minWidth: min?.width ?? base.minWidth,
      minHeight: min?.height ?? base.minHeight,
      maxWidth: max?.width ?? base.maxWidth,
      maxHeight: max?.height ?? base.maxHeight,
    ).normalize();
    if (fixed != null) {
      double held(double asked, double? lo, double? hi) {
        final least = lo ?? 0.0;
        return asked.clamp(least, math.max(least, hi ?? double.infinity));
      }

      if (fixed.width.isFinite) {
        final w = held(fixed.width, min?.width, max?.width);
        box = box.copyWith(minWidth: w, maxWidth: w);
      }
      if (fixed.height.isFinite) {
        final h = held(fixed.height, min?.height, max?.height);
        box = box.copyWith(minHeight: h, maxHeight: h);
      }
    }
    return box;
  }

  /// The size limits for a component without a default size, such as a badge;
  /// null if the style sets none.
  BoxConstraints? get sizeConstraints =>
      minimumSize == null && maximumSize == null && fixedSize == null
      ? null
      : boxOf(const BoxConstraints());

  /// [child] within [sizeConstraints].
  Widget constrain(Widget child) => switch (sizeConstraints) {
    null => child,
    final box => ConstrainedBox(constraints: box, child: child),
  };
}

/// Tells the components on a card, such as the rows in a [ClayGroup], which
/// corners the card has, so that theirs fit. Put one round the content of a
/// card of your own.
///
/// A component can keep its own corners; see [ClayMerge].
///
/// ```dart
/// ClaySlabCorner(
///   radius: 28,
///   child: Column(children: [ClayListTile(title: Text('Wi-Fi'), onTap: () {})]),
/// )
/// ```
class ClaySlabCorner extends InheritedWidget {
  /// Gives the components in [child] the [radius] and the [shape] of their
  /// card.
  const ClaySlabCorner({
    super.key,
    required this.radius,
    this.shape,
    required super.child,
  });

  /// The corner radius of the card.
  final double radius;

  /// The shape of the card, if it has one of its own; null uses the [radius].
  final OutlinedBorder? shape;

  /// The card round [context], or null.
  ///
  /// ```dart
  /// final corner = ClaySlabCorner.maybeOf(context)?.radius;
  /// ```
  static ClaySlabCorner? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClaySlabCorner>();

  /// The corner radius of the card round [context], or null.
  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClaySlabCorner>()?.radius;

  /// The shape of the card round [context]; null without a card, and for a card
  /// without a shape of its own.
  static OutlinedBorder? shapeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClaySlabCorner>()?.shape;

  @override
  bool updateShouldNotify(ClaySlabCorner old) =>
      old.radius != radius || old.shape != shape;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('radius', radius))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      );
  }
}

/// The card that a component of the type [kind] fits its corners to; null
/// without a card, or if the component keeps its own corners.
ClaySlabCorner? claySlabFor(BuildContext context, Type kind) =>
    ClayMerge.resolve(context, kind: kind) == ClayMerge.separate
    ? null
    : ClaySlabCorner.maybeOf(context);
