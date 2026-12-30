import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../shapes.dart';
import '../theme.dart';

/// The states for a style, from a control's own flags.
Set<WidgetState> minimalStates({
  bool enabled = true,
  bool pressed = false,
  bool hovered = false,
  bool focused = false,
  bool selected = false,
  bool error = false,
}) => <WidgetState>{
  if (!enabled) WidgetState.disabled,
  if (pressed) WidgetState.pressed,
  if (hovered) WidgetState.hovered,
  if (focused) WidgetState.focused,
  if (selected) WidgetState.selected,
  if (error) WidgetState.error,
};

/// What Minimal's components read from their styles.
extension MinimalStyleReading on RawStyleOf {
  /// The highlight's colour for these states.
  Color? get resolvedOverlayColor =>
      RawStyle.first(layers, (s) => s.overlayColor, states);

  /// The padding in [context]'s text direction.
  EdgeInsets? paddingIn(BuildContext context) =>
      padding(Directionality.of(context));

  /// Whether a style sets a `shape`, `borderRadius` or `corners`.
  bool get shaped => shape != null || borderRadius != null || corners != null;

  /// The shape a style sets, or else [own]. [corner] is the step that its
  /// `corners` start from.
  OutlinedBorder outlineOr(
    MinimalThemeData t,
    RawCorner corner,
    OutlinedBorder own,
  ) => shaped ? outline(t, corner) : own;

  /// The border: a style's `side`, or else its `sideColor` or [own] in [width].
  ///
  /// In an error state [own] wins, unless the style sets a colour for
  /// [WidgetState.error] itself.
  BorderSide borderSide(Color? own, double width) {
    final whole = sideIn(own);
    if (whole != null) return whole;
    final colour = edgeIn ?? own;
    // A width of 0 is no rim (a BorderSide of 0 would paint a hairline).
    return colour == null || width <= 0
        ? BorderSide.none
        : BorderSide(color: colour, width: width);
  }

  /// A style's `side`. In an error state it takes the colour [own], unless it
  /// was set for [WidgetState.error] itself.
  BorderSide? sideIn(Color? own) {
    final whole = side;
    return whole != null && own != null && _plainInError((l) => l.side)
        ? whole.copyWith(color: own)
        : whole;
  }

  /// A style's `sideColor`; null in an error state, unless it was set for
  /// [WidgetState.error] itself.
  Color? get edgeIn =>
      sideColor != null && _plainInError((l) => l.sideColor) ? null : sideColor;

  /// Whether there is an error and [slot] has no value of its own for it.
  bool _plainInError<T>(WidgetStateProperty<T?>? Function(RawStyle l) slot) {
    if (!states.contains(WidgetState.error)) return false;
    final calm = {...states}..remove(WidgetState.error);
    return RawStyle.first(layers, slot, states) ==
        RawStyle.first(layers, slot, calm);
  }

  /// A line at one side: a style's `side`, or else [own] in the style's
  /// `sideColor`.
  BorderSide rule(BorderSide own) =>
      side ?? (sideColor == null ? own : own.copyWith(color: sideColor));

  /// [own] with a style's `textStyle` over it, in [colour].
  TextStyle text(TextStyle own, Color colour) {
    final layered = textStyle;
    return (layered == null ? own : own.merge(layered)).copyWith(color: colour);
  }

  /// The highlight, the shape and the tap target as one style for a
  /// `MinimalPressable`; null when no style is set.
  RawStyle? get press {
    if (layers.every((l) => l == null)) return null;
    return RawStyle(
      overlayColor: WidgetStateProperty.resolveWith(
        (s) => RawStyle.first(layers, (l) => l.overlayColor, s),
      ),
      shape: WidgetStateProperty.resolveWith(
        (s) => RawStyle.first(layers, (l) => l.shape, s),
      ),
      tapTargetSize: tapTargetSize,
    );
  }

  /// As [press], without the shape.
  RawStyle? get pressStyle {
    if (layers.every((l) => l == null)) return null;
    return RawStyle(
      overlayColor: WidgetStateProperty.resolveWith(
        (s) => RawStyle.first(layers, (l) => l.overlayColor, s),
      ),
      tapTargetSize: tapTargetSize,
    );
  }

  /// [own] changed by a style's `fixedSize`, `maximumSize` and `minimumSize`.
  Size boxSize(Size own) {
    final fixed = fixedSize;
    var w = fixed != null && fixed.width.isFinite ? fixed.width : own.width;
    var h = fixed != null && fixed.height.isFinite ? fixed.height : own.height;
    if (maximumSize case final most?) {
      w = math.min(w, most.width);
      h = math.min(h, most.height);
    }
    if (minimumSize case final least?) {
      w = math.max(w, least.width);
      h = math.max(h, least.height);
    }
    return Size(w, h);
  }

  /// [own] changed by a style's `minimumSize`, `maximumSize` and `fixedSize`.
  BoxConstraints boxConstraints([BoxConstraints? own]) {
    final least = minimumSize, most = maximumSize, fixed = fixedSize;
    final given = own ?? const BoxConstraints();
    if (least == null && most == null && fixed == null) return given;
    var c = given;
    if (least != null) {
      c = c.copyWith(
        minWidth: least.width,
        minHeight: least.height,
        maxWidth: math.max(c.maxWidth, least.width),
        maxHeight: math.max(c.maxHeight, least.height),
      );
    }
    if (most != null) {
      c = c.copyWith(
        maxWidth: most.width,
        maxHeight: most.height,
        minWidth: math.min(c.minWidth, most.width),
        minHeight: math.min(c.minHeight, most.height),
      );
    }
    if (fixed != null) {
      if (fixed.width.isFinite) {
        c = c.copyWith(minWidth: fixed.width, maxWidth: fixed.width);
      }
      if (fixed.height.isFinite) {
        c = c.copyWith(minHeight: fixed.height, maxHeight: fixed.height);
      }
    }
    return c;
  }

  /// [child] in the widths a style sets; its height stays.
  Widget sizedAcross(Widget child) {
    final box = boxConstraints();
    final widths = BoxConstraints(
      minWidth: box.minWidth,
      maxWidth: box.maxWidth,
    );
    return widths == const BoxConstraints()
        ? child
        : ConstrainedBox(constraints: widths, child: child);
  }

  /// [child] in [boxConstraints].
  Widget sized(Widget child, [BoxConstraints? own]) {
    final box = boxConstraints(own);
    return box == const BoxConstraints()
        ? child
        : ConstrainedBox(constraints: box, child: child);
  }

  /// [rows] under the line [own], or in a frame when a style sets a background
  /// or a shape. [ruleTakesRoom] puts the line above the rows instead of on
  /// them.
  Widget group(
    BuildContext context,
    MinimalThemeData t,
    Widget rows, {
    required BorderSide? own,
    bool ruleTakesRoom = false,
    RawCorner corner = RawCorner.medium,
  }) {
    final room = paddingIn(context);
    final inner = room == null ? rows : Padding(padding: room, child: rows);
    if (!shaped && backgroundColor == null) {
      if (own == null) return inner;
      final ruled = BoxDecoration(border: Border(top: rule(own)));
      return ruleTakesRoom
          ? Container(decoration: ruled, child: inner)
          : DecoratedBox(decoration: ruled, child: inner);
    }
    final frame = outline(t, corner);
    return DecoratedBox(
      decoration: minimalFrame(
        frame,
        fill: backgroundColor,
        side: borderSide(null, t.hairline),
        shadows: lift(t, null),
      ),
      child: minimalClip(frame, child: inner),
    );
  }

  /// The shadows: a style's `shadows`, or else [own] as strong as its `depth`.
  /// When [own] is null, a `depth` scales the theme's small shadow.
  List<BoxShadow>? lift(MinimalThemeData t, List<BoxShadow>? own) {
    if (shadows case final given?) return given;
    final d = depth;
    if (d == null) return own;
    if (d <= 0) return null;
    return [for (final s in own ?? t.shadowSm) s.scale(d)];
  }
}

/// What Minimal's components read of their corners.
extension MinimalCornerReading on RawStyleOf {
  /// The shape: a style's `shape`, or else its `borderRadius`, or else its
  /// `corners` over the step [own].
  OutlinedBorder outline(MinimalThemeData t, RawCorner own) =>
      shape ?? radiusOutline(t) ?? minimalCornersOutline(t, corners, own);

  /// A style's `borderRadius` as a shape; null when there is none.
  OutlinedBorder? radiusOutline(MinimalThemeData t) {
    final radius = borderRadius;
    return radius == null ? null : minimalRadiusOutline(t, radius);
  }

  /// A style's `corners` over the step [own]; null when there are none, or when
  /// a `shape` or `borderRadius` wins.
  RawCorners? heldCorners(MinimalThemeData t, RawCorner own) =>
      shape != null || borderRadius != null
      ? null
      : minimalHeldCorners(t, corners, own);
}

/// The shape of a track or a page dot: the one in [so], or else round ends.
/// Square in a theme with square corners.
OutlinedBorder minimalTrackOutline(MinimalThemeData t, RawStyleOf so) =>
    so.shaped || t.shapes.square
    ? so.outline(t, RawCorner.full)
    : const StadiumBorder();

// A capsule role squares with a square scheme.
RawCorner _ownStep(MinimalThemeData t, RawCorner own) =>
    own == RawCorner.full && t.shapes.square ? RawCorner.none : own;

/// The tap target [want], never below the minimum at [context]; null stays
/// null.
Size? minimalRaisedTarget(BuildContext context, Size? want) {
  if (want == null) return null;
  final floor = RawTapTargets.of(context).sizeOn();
  return Size(
    math.max(want.width, floor.width),
    math.max(want.height, floor.height),
  );
}

/// [radius] as a shape, with the theme's kind of corners.
OutlinedBorder minimalRadiusOutline(
  MinimalThemeData t,
  BorderRadiusGeometry radius,
) {
  final style = t.shapeScheme.corners.style;
  return style == RawCornerStyle.round
      ? RoundedRectangleBorder(borderRadius: radius)
      : RawCornerBorder(style: style, borderRadius: radius);
}

/// [corners] over the step [own]; null when they are empty.
RawCorners? minimalHeldCorners(
  MinimalThemeData t,
  RawCorners? corners,
  RawCorner own,
) {
  if (corners == null || corners.isEmpty) return null;
  return corners.over(RawCorners.all(_ownStep(t, own)));
}

/// The shape of [corners] over the step [own].
OutlinedBorder minimalCornersOutline(
  MinimalThemeData t,
  RawCorners? corners,
  RawCorner own,
) {
  final held = minimalHeldCorners(t, corners, own);
  return held == null ? t.shapes.at(own) : t.shapeScheme.corners.borderOf(held);
}

/// The shape of cell [index] of [count] in a frame with the corners [held],
/// [inset] px inside it. Only the outer corners are round.
OutlinedBorder minimalHeldCell(
  MinimalThemeData t,
  RawCorners held, {
  required int index,
  required int count,
  double inset = 0,
  Axis axis = Axis.horizontal,
}) {
  final first = index == 0, last = index == count - 1;
  final cell = axis == Axis.horizontal
      ? RawCorners(
          topStart: first ? held.topStart : null,
          bottomStart: first ? held.bottomStart : null,
          topEnd: last ? held.topEnd : null,
          bottomEnd: last ? held.bottomEnd : null,
        )
      : RawCorners(
          topStart: first ? held.topStart : null,
          topEnd: first ? held.topEnd : null,
          bottomStart: last ? held.bottomStart : null,
          bottomEnd: last ? held.bottomEnd : null,
        );
  final border = t.shapeScheme.corners.borderOf(cell);
  return inset == 0 ? border : border.inset(EdgeInsets.all(inset));
}

/// The shape of item [index] of [count] in a frame with the corners [held],
/// [inset] px inside it. The items stand apart, so their inner corners take
/// [own].
OutlinedBorder minimalHeldKey(
  MinimalThemeData t,
  RawCorners held,
  RawCorner own, {
  required int index,
  required int count,
  double inset = 0,
}) {
  if (held
      case RawCorners(
        :final topStart?,
        :final topEnd,
        :final bottomStart,
        :final bottomEnd,
      )
      when topStart == topEnd &&
          topEnd == bottomStart &&
          bottomStart == bottomEnd) {
    own = topStart;
  }
  final first = index == 0, last = index == count - 1;
  final key = RawCorners(
    topStart: first ? held.topStart : own,
    bottomStart: first ? held.bottomStart : own,
    topEnd: last ? held.topEnd : own,
    bottomEnd: last ? held.bottomEnd : own,
  );
  final border = t.shapeScheme.corners.borderOf(key);
  return inset == 0 ? border : border.inset(EdgeInsets.all(inset));
}

/// [layers] as one style, the first one that sets a value winning; null when
/// all are null.
MinimalStyle? minimalLayered(List<MinimalStyle?> layers) {
  final set = [for (final l in layers) ?l];
  if (set.isEmpty) return null;
  if (set.length == 1) return set.single;
  WidgetStateProperty<T?> each<T>(
    WidgetStateProperty<T?>? Function(MinimalStyle s) slot,
  ) => WidgetStateProperty.resolveWith((s) => MinimalStyle.first(set, slot, s));
  T? given<T>(T? Function(MinimalStyle s) slot) {
    for (final l in set) {
      if (slot(l) case final value?) return value;
    }
    return null;
  }

  return MinimalStyle(
    backgroundColor: each((s) => s.backgroundColor),
    foregroundColor: each((s) => s.foregroundColor),
    iconColor: each((s) => s.iconColor),
    sideColor: each((s) => s.sideColor),
    overlayColor: each((s) => s.overlayColor),
    side: each((s) => s.side),
    shape: each((s) => s.shape),
    borderRadius: each((s) => s.borderRadius),
    corners: each((s) => s.corners),
    padding: each((s) => s.padding),
    minimumSize: each((s) => s.minimumSize),
    maximumSize: each((s) => s.maximumSize),
    fixedSize: each((s) => s.fixedSize),
    alignment: given((s) => s.alignment),
    textStyle: each((s) => s.textStyle),
    iconSize: each((s) => s.iconSize),
    mouseCursor: each((s) => s.mouseCursor),
    depth: each((s) => s.depth),
    shadows: each((s) => s.shadows),
    tapTargetSize: given((s) => s.tapTargetSize),
    motion: given((s) => s.motion),
    backgroundBuilder: given((s) => s.backgroundBuilder),
    foregroundBuilder: given((s) => s.foregroundBuilder),
    slots: {
      for (final key in {for (final l in set) ...l.slots.keys})
        key: WidgetStateProperty.resolveWith(
          (s) => MinimalStyle.first(set, (l) => l.slots[key], s),
        ),
    },
  );
}

/// A line of [width] in [color]; none when the width is 0.
BorderSide minimalLineSide(Color color, double width) =>
    width <= 0 ? BorderSide.none : BorderSide(color: color, width: width);

/// [shape] with a background, a border and shadows. Without a [side] it keeps
/// its own.
Decoration minimalFrame(
  OutlinedBorder shape, {
  Color? fill,
  BorderSide side = BorderSide.none,
  List<BoxShadow>? shadows,
}) {
  final rim = side == BorderSide.none ? shape.side : side;
  if (shape is RoundedRectangleBorder && rim.strokeOutset <= 0) {
    return RawBoxDecoration(
      color: fill,
      borderRadius: shape.borderRadius,
      border: rim == BorderSide.none ? null : Border.fromBorderSide(rim),
      boxShadow: shadows,
    );
  }
  return RawShapeDecoration(
    color: fill,
    shape: minimalRimmed(shape, rim),
    shadows: shadows,
  );
}

/// [shape] with the border [side]. Square corners stay square when the border
/// is outside.
OutlinedBorder minimalRimmed(OutlinedBorder shape, BorderSide side) =>
    (side.strokeOutset > 0 &&
                (shape is RoundedRectangleBorder ||
                    shape is BeveledRectangleBorder)
            ? RawCornerBorder.maybeFrom(shape)!
            : shape)
        .copyWith(side: side);

/// [shape] made larger or smaller by [factor].
OutlinedBorder minimalScaled(OutlinedBorder shape, double factor) {
  if (factor == 1) return shape;
  final scaled = shape.scale(factor);
  return scaled is OutlinedBorder ? scaled : shape;
}

/// The shape of cell [index] of [count] in [frame], [inset] px inside it. Only
/// the outer corners are round.
OutlinedBorder minimalCell(
  OutlinedBorder frame, {
  required int index,
  required int count,
  double inset = 0,
  Axis axis = Axis.horizontal,
}) {
  final whole = MinimalShapes.radiusOf(frame);
  final r = Radius.circular(
    whole >= MinimalShapes.fullRadius
        ? MinimalShapes.fullRadius
        : (whole - inset).clamp(0.0, double.infinity),
  );
  final first = index == 0;
  final last = index == count - 1;
  final BorderRadiusGeometry radius = axis == Axis.horizontal
      ? BorderRadiusDirectional.horizontal(
          start: first ? r : Radius.zero,
          end: last ? r : Radius.zero,
        )
      : BorderRadius.vertical(
          top: first ? r : Radius.zero,
          bottom: last ? r : Radius.zero,
        );
  return switch (frame) {
    final BeveledRectangleBorder s => s.copyWith(borderRadius: radius),
    final ContinuousRectangleBorder s => s.copyWith(borderRadius: radius),
    final RoundedSuperellipseBorder s => s.copyWith(borderRadius: radius),
    _ => RoundedRectangleBorder(borderRadius: radius),
  };
}

/// [child] cut to [shape].
Widget minimalClip(OutlinedBorder shape, {required Widget child}) =>
    switch (shape) {
      RoundedRectangleBorder(:final borderRadius) => ClipRRect(
        borderRadius: borderRadius,
        child: child,
      ),
      _ => Builder(
        builder: (context) => ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.maybeOf(context),
          ),
          child: child,
        ),
      ),
    };
