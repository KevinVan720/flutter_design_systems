// How a part reads the RawStyle slots that size and shape it, as Material's
// ButtonStyle does: the part's style, then its theme style, then Terminal's
// own drawing. Nothing set: the part draws exactly as Terminal does.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../style.dart';

/// The size that [own] gives; [fallback] where it gives none.
Size termControlSize(RawStyleOf own, Size fallback) {
  var w = fallback.width;
  var h = fallback.height;
  final fixed = own.fixedSize;
  if (fixed != null) {
    if (fixed.width.isFinite) w = fixed.width;
    if (fixed.height.isFinite) h = fixed.height;
  }
  final min = own.minimumSize;
  if (min != null) {
    w = math.max(w, min.width);
    h = math.max(h, min.height);
  }
  final max = own.maximumSize;
  if (max != null) {
    w = math.min(w, max.width);
    h = math.min(h, max.height);
  }
  return Size(w, h);
}

/// [child] with the padding that [own] gives.
Widget termPadded(RawStyleOf own, TextDirection direction, Widget child) {
  final padding = own.padding(direction);
  return padding == null ? child : Padding(padding: padding, child: child);
}

/// [child] on [color], in [outline] if there is one.
Widget termFill(OutlinedBorder? outline, Color color, Widget child) =>
    outline == null
    ? ColoredBox(color: color, child: child)
    : DecoratedBox(
        decoration: ShapeDecoration(color: color, shape: outline),
        child: child,
      );

/// The outline, the border and the shadows of [style], without its colours and
/// texts.
RawStyle? termSurfaceOf(RawStyle? style) => style == null
    ? null
    : RawStyle(
        shape: style.shape,
        borderRadius: style.borderRadius,
        corners: style.corners,
        side: style.side,
        shadows: style.shadows,
      );

/// Whether [own] gives a size.
bool termSizes(RawStyleOf own) =>
    own.fixedSize != null || own.minimumSize != null || own.maximumSize != null;

/// [child] in the size that [own] gives, at its alignment.
Widget termSized(
  RawStyleOf own,
  Widget child, {
  AlignmentGeometry alignment = AlignmentDirectional.centerStart,
}) {
  if (!termSizes(own)) return child;
  return ConstrainedBox(
    constraints: termConstraintsOf(own),
    child: Align(
      alignment: own.alignment ?? alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: child,
    ),
  );
}

/// [child] filling the size that [own] gives.
Widget termConstrained(RawStyleOf own, Widget child) => termSizes(own)
    ? ConstrainedBox(constraints: termConstraintsOf(own), child: child)
    : child;

/// The size that [own] gives, as constraints.
BoxConstraints termConstraintsOf(RawStyleOf own) {
  final min = own.minimumSize;
  final max = own.maximumSize;
  var c = BoxConstraints(
    minWidth: min?.width ?? 0,
    minHeight: min?.height ?? 0,
    maxWidth: max?.width ?? double.infinity,
    maxHeight: max?.height ?? double.infinity,
  );
  final fixed = own.fixedSize;
  if (fixed != null) {
    if (fixed.width.isFinite) {
      final w = fixed.width.clamp(c.minWidth, c.maxWidth);
      c = c.copyWith(minWidth: w, maxWidth: w);
    }
    if (fixed.height.isFinite) {
      final h = fixed.height.clamp(c.minHeight, c.maxHeight);
      c = c.copyWith(minHeight: h, maxHeight: h);
    }
  }
  return c;
}

/// [child] cut to the outline that [own] gives, with its border.
Widget termShaped(RawStyleOf own, TextDirection direction, Widget child) =>
    termShapedAs(termOutlineOf(own), termSideGiven(own), direction, child);

/// [child] cut to [outline], with the border [side].
Widget termShapedAs(
  OutlinedBorder? outline,
  BorderSide? side,
  TextDirection direction,
  Widget child,
) {
  if (outline == null && side == null) return child;
  final shape = outline ?? const RoundedRectangleBorder();
  var out = outline == null
      ? child
      : ClipPath(
          clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
          child: child,
        );
  if (side != null && side.style != BorderStyle.none && side.width > 0) {
    out = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
      child: out,
    );
  }
  return out;
}

/// Tells what is in a frame about its outline, so that the corners inside match
/// it.
class TermNest extends InheritedWidget {
  /// Gives the [outline] of a frame to all in it.
  const TermNest({
    super.key,
    required this.outline,
    required this.inset,
    this.controls = false,
    required super.child,
  });

  /// The outline of the frame; null for Terminal's own.
  final OutlinedBorder? outline;

  /// The distance from the frame's line to what is inside.
  final double inset;

  /// Whether it counts for controls, as in a button group, and not for rows.
  final bool controls;

  /// The nearest frame around [context]; null if there is none.
  static TermNest? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TermNest>();

  @override
  bool updateShouldNotify(TermNest oldWidget) =>
      oldWidget.outline != outline ||
      oldWidget.inset != inset ||
      oldWidget.controls != controls;
}

/// The outline of something [inset] inside [frame].
OutlinedBorder termNested(OutlinedBorder frame, double inset) {
  final shrunk = termConcentric(frame, -inset);
  return shrunk is OutlinedBorder ? shrunk : frame;
}

/// The frame that a component follows; null if its own style [param] gives a
/// shape.
TermNest? termNestOf(
  BuildContext context,
  RawStyle? param, [
  Set<WidgetState> states = const {},
  bool control = false,
]) {
  if (param != null && termOutlineOf(RawStyleOf([param], states)) != null) {
    return null;
  }
  final nest = TermNest.maybeOf(context);
  return nest?.outline == null || nest!.controls != control ? null : nest;
}

/// The outline of a component that can be in a frame; null for Terminal's own.
OutlinedBorder? termOutlineIn(
  BuildContext context,
  RawStyleOf own,
  RawStyle? param, {
  Set<WidgetState> states = const {},
  double within = 0,
  bool control = false,
}) {
  final nest = termNestOf(context, param, states, control);
  if (nest == null) return termOutlineOf(own);
  return termNested(nest.outline!, nest.inset + within);
}

/// The outline that [own] gives by its shape, its radius or its corners; null
/// for Terminal's own.
OutlinedBorder? termOutlineOf(RawStyleOf own) {
  final shape = own.shape;
  if (shape != null) return shape.copyWith(side: BorderSide.none);
  final radius = own.borderRadius;
  if (radius != null) return RoundedRectangleBorder(borderRadius: radius);
  final corners = own.corners;
  if (corners != null) return const RawCornerScale().borderOf(corners);
  return null;
}

/// The border that [own] gives; [color] and [width] where it gives none.
({Color color, double width}) termSideOf(
  RawStyleOf own,
  Color color,
  double width,
) {
  final shapeSide = own.shape?.side;
  final side =
      own.side ??
      (shapeSide == null || shapeSide == BorderSide.none ? null : shapeSide);
  if (side == null) return (color: color, width: width);
  if (side.style == BorderStyle.none) return (color: color, width: 0);
  return (
    color: termKeepsStateColor(own) ? color : side.color,
    width: side.width,
  );
}

const Set<WidgetState> _signals = {WidgetState.error, WidgetState.disabled};

/// Whether a component that is wrong or disabled keeps the colour of that
/// state, although [own] gives a border.
bool termKeepsStateColor(RawStyleOf own) {
  if (!own.states.any(_signals.contains)) return false;
  final calm = own.at(own.states.difference(_signals));
  return termSideGiven(own)?.color == termSideGiven(calm)?.color &&
      own.sideColor == calm.sideColor;
}

/// The side colour that [own] gives; null if the state's colour is kept.
Color? termEdgeOf(RawStyleOf own) =>
    termKeepsStateColor(own) ? null : own.sideColor;

/// [shape] made larger by [by] on every side, with corners that match.
ShapeBorder termConcentric(ShapeBorder shape, double by) {
  if (by == 0) return shape;
  BorderRadiusGeometry grow(BorderRadiusGeometry r) {
    Radius g(Radius x) =>
        Radius.elliptical(math.max(0, x.x + by), math.max(0, x.y + by));
    return switch (r) {
      final BorderRadius b => BorderRadius.only(
        topLeft: g(b.topLeft),
        topRight: g(b.topRight),
        bottomLeft: g(b.bottomLeft),
        bottomRight: g(b.bottomRight),
      ),
      final BorderRadiusDirectional b => BorderRadiusDirectional.only(
        topStart: g(b.topStart),
        topEnd: g(b.topEnd),
        bottomStart: g(b.bottomStart),
        bottomEnd: g(b.bottomEnd),
      ),
      _ => r,
    };
  }

  return switch (shape) {
    final RawCornerBorder s =>
      by > 0 ? s.outset(EdgeInsets.all(by)) : s.inset(EdgeInsets.all(-by)),
    final RoundedRectangleBorder s => s.copyWith(
      borderRadius: grow(s.borderRadius),
    ),
    final ContinuousRectangleBorder s => s.copyWith(
      borderRadius: grow(s.borderRadius),
    ),
    final BeveledRectangleBorder s => s.copyWith(
      borderRadius: grow(s.borderRadius),
    ),
    _ => shape,
  };
}

/// The path of [shape] around [rect], made larger by [by].
Path termOutlinePath(
  ShapeBorder shape,
  Rect rect,
  TextDirection textDirection, {
  double by = 0,
}) => termConcentric(
  shape,
  by,
).getOuterPath(rect.inflate(by), textDirection: textDirection);

/// Paints [shadows] around [path], and not inside it.
void termPaintShadows(Canvas canvas, Path path, List<BoxShadow> shadows) {
  if (shadows.isEmpty) return;
  var reach = 0.0;
  for (final s in shadows) {
    reach = math.max(
      reach,
      s.offset.distance + s.blurRadius * 2 + s.spreadRadius.abs(),
    );
  }
  final outside = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(path.getBounds().inflate(reach + 1))
    ..addPath(path, Offset.zero);
  canvas
    ..save()
    ..clipPath(outside);
  for (final s in shadows) {
    canvas.drawPath(path.shift(s.offset), s.toPaint());
  }
  canvas.restore();
}

/// [child] on [color], with the outline and the border that [own] gives.
Widget termBackground(RawStyleOf own, Color color, Widget child) {
  final shapeSide = own.shape?.side;
  final side =
      own.side ??
      (shapeSide == null || shapeSide == BorderSide.none ? null : shapeSide);
  return termBackgroundAs(termOutlineOf(own), side, color, child);
}

/// [child] on [color], with [outline] and the border [side].
Widget termBackgroundAs(
  OutlinedBorder? outline,
  BorderSide? side,
  Color color,
  Widget child,
) {
  if (outline == null && side == null) {
    return ColoredBox(color: color, child: child);
  }
  return DecoratedBox(
    decoration: ShapeDecoration(
      color: color,
      shape: (outline ?? const RoundedRectangleBorder()).copyWith(
        side: side ?? BorderSide.none,
      ),
    ),
    child: child,
  );
}

/// Whether [own] gives an outline or a border.
bool termOutlined(RawStyleOf own) =>
    own.shape != null ||
    own.borderRadius != null ||
    own.corners != null ||
    own.side != null;

/// The border that [own] gives; null if it gives none.
BorderSide? termSideGiven(RawStyleOf own) {
  final shapeSide = own.shape?.side;
  return own.side ??
      (shapeSide == null || shapeSide == BorderSide.none ? null : shapeSide);
}

/// The mouse cursor over a control: that of the first of [layers] that gives
/// one, or else a hand.
MouseCursor termMouseCursor(
  List<TermStyle?> layers, {
  bool enabled = true,
  MouseCursor? standard,
}) =>
    RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor ??
    standard ??
    (enabled ? SystemMouseCursors.click : SystemMouseCursors.basic);

/// [termMouseCursor] for a control that asks for it by its states.
WidgetStateProperty<MouseCursor> termMouseCursorByState(
  List<TermStyle?> layers,
) => WidgetStateProperty.resolveWith(
  (states) =>
      RawStyleOf(layers, states).mouseCursor ??
      WidgetStateMouseCursor.clickable.resolve(states),
);

/// The mouse cursor that [layers] give; null if none does.
MouseCursor? termStateCursor(
  List<TermStyle?> layers, {
  MouseCursor? standard,
}) => layers.every((s) => s?.mouseCursor == null)
    ? null
    : _StyleCursor(layers, standard ?? WidgetStateMouseCursor.clickable);

class _StyleCursor extends WidgetStateMouseCursor {
  const _StyleCursor(this.layers, this.standard);

  final List<TermStyle?> layers;
  final MouseCursor standard;

  @override
  MouseCursor resolve(Set<WidgetState> states) {
    final cursor = RawStyleOf(layers, states).mouseCursor ?? standard;
    return cursor is WidgetStateMouseCursor ? cursor.resolve(states) : cursor;
  }

  @override
  String get debugDescription => 'TermStyleCursor';
}

/// [child] with the mouse cursor that [layers] give, if one does.
Widget termCursorOver(
  List<TermStyle?> layers,
  Set<WidgetState> states,
  Widget child,
) {
  if (layers.every((s) => s?.mouseCursor == null)) return child;
  final cursor = RawStyleOf(layers, states).mouseCursor;
  return cursor == null ? child : MouseRegion(cursor: cursor, child: child);
}
