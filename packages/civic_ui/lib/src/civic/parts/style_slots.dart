/// Helpers with which a component uses the sizes, shape, border and padding of
/// a [CivicStyle].
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';
import 'paint.dart';

/// The border for an error or for something disabled, made from the one of the
/// style; null when the style has none.
BorderSide? civicSignalSide(CivicThemeData t, RawStyleOf so) {
  const signals = {WidgetState.error, WidgetState.disabled};
  if (!so.states.any(signals.contains)) return null;
  final side = so.side, edge = so.sideColor;
  if (side == null && edge == null) return null;
  final rest = so.at(so.states.difference(signals));
  final rim = side ?? BorderSide(width: civicFieldEdge(t));
  if (side != null && side.color != rest.side?.color) return side;
  if (edge != null && edge != rest.sideColor) return rim.copyWith(color: edge);
  if (so.states.contains(WidgetState.error)) {
    return rim.copyWith(color: t.danger);
  }
  final app = side?.color ?? edge!;
  final color = Color.lerp(
    t.background,
    app.withValues(alpha: 1),
    t.isDark ? .24 : .30,
  )!;
  return rim.copyWith(color: color.withValues(alpha: app.a));
}

/// Whether the style [so] sets a size.
bool civicAsksSize(RawStyleOf so) =>
    so.fixedSize != null || so.minimumSize != null || so.maximumSize != null;

/// The limits for a box from the sizes of [so]; [own] is the least size when
/// the style has none.
BoxConstraints civicAskedBox(RawStyleOf so, {Size own = Size.zero}) {
  final fixed = so.fixedSize;
  final least = so.minimumSize ?? (fixed == null ? own : Size.zero);
  final most = so.maximumSize ?? Size.infinite;
  var minWidth = least.width, minHeight = least.height;
  var maxWidth = math.max(minWidth, most.width);
  var maxHeight = math.max(minHeight, most.height);
  if (fixed != null && fixed.width.isFinite) {
    minWidth = maxWidth = fixed.width.clamp(minWidth, maxWidth);
  }
  if (fixed != null && fixed.height.isFinite) {
    minHeight = maxHeight = fixed.height.clamp(minHeight, maxHeight);
  }
  return BoxConstraints(
    minWidth: minWidth,
    minHeight: minHeight,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
  );
}

/// The size from [so], or [own] when the style has none.
Size civicAskedSize(RawStyleOf so, Size own) {
  if (!civicAsksSize(so)) return own;
  return civicAskedBox(so, own: own).constrain(so.fixedSize ?? own);
}

/// [child] in the size of [so].
Widget civicSized(RawStyleOf so, Widget child) => civicAsksSize(so)
    ? ConstrainedBox(constraints: civicAskedBox(so), child: child)
    : child;

/// Whether the style [so] sets the shape or the corners.
bool civicGivesOutline(RawStyleOf so) =>
    so.shape != null || so.borderRadius != null || so.corners != null;

/// [child] with the shape, border and shadows of [so]. Without a shape in the
/// style it is [own], or the corners of [step].
Widget civicOutlined(
  BuildContext context,
  RawStyleOf so,
  Widget child, {
  RawCorner step = RawCorner.none,
  OutlinedBorder? own,
  Color? fill,
}) {
  final side = civicSignalSide(context.civicTheme, so) ?? so.side;
  final shadows = so.shadows;
  final outline = civicGivesOutline(so);
  if (!outline && side == null && (shadows == null || shadows.isEmpty)) {
    return child;
  }
  final shape = outline || own == null
      ? civicShape(context.civicTheme, so, step)
      : own;
  final direction = Directionality.of(context);
  Widget out = child;
  if (outline || own != null) {
    out = ClipPath(
      clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
      child: out,
    );
  }
  if (fill != null) {
    out = DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: shape),
      child: out,
    );
  }
  if (side != null) {
    out = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
      child: out,
    );
  }
  return civicCast(shadows, shape, out);
}

/// [outer] made smaller by [by] on every side, with corners that fit inside it.
OutlinedBorder civicInset(
  OutlinedBorder outer,
  double by,
  TextDirection direction,
) {
  BorderRadius less(BorderRadiusGeometry r) {
    final c = r.resolve(direction);
    Radius cut(Radius x) =>
        Radius.elliptical(math.max(0, x.x - by), math.max(0, x.y - by));
    return BorderRadius.only(
      topLeft: cut(c.topLeft),
      topRight: cut(c.topRight),
      bottomLeft: cut(c.bottomLeft),
      bottomRight: cut(c.bottomRight),
    );
  }

  final bare = outer.copyWith(side: BorderSide.none);
  return switch (bare) {
    RoundedRectangleBorder(:final borderRadius) => RoundedRectangleBorder(
      borderRadius: less(borderRadius),
    ),
    BeveledRectangleBorder(:final borderRadius) => BeveledRectangleBorder(
      borderRadius: less(borderRadius),
    ),
    ContinuousRectangleBorder(:final borderRadius) => ContinuousRectangleBorder(
      borderRadius: less(borderRadius),
    ),
    RoundedSuperellipseBorder(:final borderRadius) => RoundedSuperellipseBorder(
      borderRadius: less(borderRadius),
    ),
    RawCornerBorder(full: false, :final borderRadius) => bare.copyWith(
      borderRadius: less(borderRadius),
    ),
    _ => bare,
  };
}

/// [outline] made larger by [by] on every side, such as for a focus ring.
ShapeBorder civicOutset(ShapeBorder outline, double by) {
  final corners = RawCornerBorder.maybeFrom(outline);
  if (corners == null) {
    return outline is OutlinedBorder
        ? outline.copyWith(side: BorderSide.none)
        : outline;
  }
  return corners.copyWith(side: BorderSide.none).outset(EdgeInsets.all(by));
}

/// The shape of a component inside another, such as a row in a card, from its
/// own style only; null when that sets none.
OutlinedBorder? civicNestedOutline(
  CivicThemeData t,
  CivicStyle? own,
  Set<WidgetState> states, {
  RawCorner step = RawCorner.none,
}) {
  final so = RawStyleOf([own], states);
  return civicGivesOutline(so) ? civicShape(t, so, step) : null;
}

/// The shape from [so] without its border; null when the style sets none.
OutlinedBorder? civicGivenOutlineOnly(CivicThemeData t, RawStyleOf so) =>
    civicGivesOutline(so) ? civicShape(t, so, RawCorner.none) : null;

/// [child] cut to the inside of [frame], [inset] from its edge.
Widget civicClipInside(
  BuildContext context,
  OutlinedBorder frame,
  double inset,
  Widget child,
) {
  final direction = Directionality.of(context);
  return ClipPath(
    clipper: ShapeBorderClipper(
      shape: civicInset(frame, inset, direction),
      textDirection: direction,
    ),
    child: child,
  );
}

/// [child] cut so that it doesn't cover the border of [frame], which is [line]
/// wide.
Widget civicInsideLine(
  BuildContext context,
  OutlinedBorder frame,
  double line,
  Widget child,
) => ClipPath(
  clipper: _InsideLine(frame, line, Directionality.of(context)),
  child: child,
);

class _InsideLine extends CustomClipper<Path> {
  const _InsideLine(this.frame, this.line, this.direction);

  final OutlinedBorder frame;
  final double line;
  final TextDirection direction;

  @override
  Path getClip(Size size) => civicInset(
    frame,
    line,
    direction,
  ).getOuterPath((Offset.zero & size).deflate(line), textDirection: direction);

  @override
  bool shouldReclip(_InsideLine old) =>
      frame != old.frame || line != old.line || direction != old.direction;
}

/// The height of a control in the style [so], without the user's text size.
double civicControlHeightOf(CivicThemeData t, RawStyleOf so) {
  final fixed = so.fixedSize?.height;
  final asked = fixed != null && fixed.isFinite
      ? fixed
      : so.minimumSize?.height ?? t.controlHeight;
  final most = so.maximumSize?.height;
  return most != null && most.isFinite ? math.min(asked, most) : asked;
}

/// The height of a control in the style [so], larger with the user's text size.
double civicGrownControlHeightOf(BuildContext context, RawStyleOf so) {
  final fixed = so.fixedSize?.height;
  final asked = fixed != null && fixed.isFinite
      ? fixed
      : RawControlBox.grownHeight(
          context,
          so.minimumSize?.height ?? context.civicTheme.controlHeight,
          context.civicText.body,
        );
  final most = so.maximumSize?.height;
  return most != null && most.isFinite ? math.min(asked, most) : asked;
}

/// The width of a field's border in the style [so].
double civicFieldEdgeOf(CivicThemeData t, RawStyleOf so) =>
    so.side?.width ?? civicFieldEdge(t);

/// The colour of a field's border in the style [so].
Color civicFieldEdgeColorOf(CivicThemeData t, RawStyleOf so) =>
    so.side?.color ?? civicFieldEdgeColor(t);

/// [child] in the width of [so].
Widget civicWidthOf(RawStyleOf so, Widget child) {
  final fixed = so.fixedSize?.width;
  final least = so.minimumSize?.width;
  final most = so.maximumSize?.width;
  if ((fixed == null || !fixed.isFinite) && least == null && most == null) {
    return child;
  }
  final minWidth = least ?? 0.0;
  final maxWidth = math.max(minWidth, most ?? double.infinity);
  final box = fixed != null && fixed.isFinite
      ? BoxConstraints.tightFor(width: fixed.clamp(minWidth, maxWidth))
      : BoxConstraints(minWidth: minWidth, maxWidth: maxWidth);
  return ConstrainedBox(constraints: box, child: child);
}

/// The shape and border from [so]; null when the style sets neither.
OutlinedBorder? civicGivenOutline(
  CivicThemeData t,
  RawStyleOf so, {
  RawCorner step = RawCorner.none,
}) => civicGivesOutline(so) || so.side != null
    ? civicShape(t, so, step, side: so.side ?? BorderSide.none)
    : null;

/// [child] on [fill] in the shape [outline]; square when null.
Widget civicFilled(Color fill, OutlinedBorder? outline, Widget child) =>
    outline == null
    ? ColoredBox(color: fill, child: child)
    : DecoratedBox(
        decoration: ShapeDecoration(color: fill, shape: outline),
        child: child,
      );

/// [child] with the icon size of [so].
Widget civicIconSized(RawStyleOf so, Widget child) => switch (so.iconSize) {
  final size? => IconTheme.merge(
    data: IconThemeData(size: size),
    child: child,
  ),
  null => child,
};

/// [child] with the text style of [so].
Widget civicTextStyled(RawStyleOf so, Widget child) => switch (so.textStyle) {
  final style? => DefaultTextStyle.merge(style: style, child: child),
  null => child,
};

/// [child] in the padding of [so].
Widget civicPadded(BuildContext context, RawStyleOf so, Widget child) =>
    switch (so.padding(Directionality.of(context))) {
      final room? => Padding(padding: room, child: child),
      null => child,
    };

/// The icon size from [so], or [own] when the style has none.
double civicIconSize(RawStyleOf so, double own) => so.iconSize ?? own;

/// The tap area from [so], never smaller than the platform's least; null when
/// the style has none.
Size? civicTapTarget(BuildContext context, RawStyleOf so) {
  final asked = so.tapTargetSize;
  if (asked == null) return null;
  final floor = RawTapTargets.of(context).sizeOn();
  return Size(
    math.max(asked.width, floor.width),
    math.max(asked.height, floor.height),
  );
}
