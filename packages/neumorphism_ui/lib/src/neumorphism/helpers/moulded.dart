// Where every part reads its style: the layers resolved at the part's states. A style's outline is drawn as given: one
// of the look's own borders (rounded, each corner its own if wanted, a stadium, a circle) carries the relief, insets and
// press the parts know how to draw.
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import '../theme.dart';

/// The style of a component in [states], from [layers]. The first one that sets a property counts.
RawStyleOf neumorphicStyleOf(
  List<NeumorphicStyle?> layers,
  Set<WidgetState> states,
) => RawStyleOf(layers, states);

/// The style [look] with the error colour for its outline in the state error, unless the app sets another one for that
/// state.
///
/// ```dart
/// final look = neumorphicStateColors(neumorphicStyleOf([style, theme.textFieldStyle], states), theme.colors);
/// ```
RawStyleOf neumorphicStateColors(RawStyleOf look, NeumorphicColors c) {
  if (!look.states.contains(WidgetState.error)) return look;
  final calm = RawStyleOf(
    look.layers,
    {...look.states}..remove(WidgetState.error),
  );
  final side = look.side;
  final edge = look.sideColor;
  final keepSide = side != null && side == calm.side;
  final keepEdge = edge != null && edge == calm.sideColor;
  if (!keepSide && !keepEdge) return look;
  return RawStyleOf([
    NeumorphicStyle(
      side: keepSide
          ? WidgetStatePropertyAll(side.copyWith(color: c.danger))
          : null,
      sideColor: keepEdge ? WidgetStatePropertyAll(c.danger) : null,
    ),
    ...look.layers,
  ], look.states);
}

/// The constraints [base] with the sizes of [look]. What the style doesn't set stays as in [base].
BoxConstraints neumorphicSizeConstraints(
  RawStyleOf look, [
  BoxConstraints base = const BoxConstraints(),
]) {
  final fixed = look.fixedSize;
  final least = look.minimumSize;
  final most = look.maximumSize;
  var constraints = BoxConstraints(
    minWidth: least?.width ?? base.minWidth,
    minHeight: least?.height ?? base.minHeight,
    maxWidth: most?.width ?? base.maxWidth,
    maxHeight: most?.height ?? base.maxHeight,
  );
  if (fixed != null) {
    constraints = constraints.tighten(
      width: fixed.width.isFinite ? fixed.width : null,
      height: fixed.height.isFinite ? fixed.height : null,
    );
  }
  return constraints;
}

/// What [layers] set for a surface: colours, outline, corners, padding and relief, but no sizes and no text.
NeumorphicStyle neumorphicSurfaceStyle(List<NeumorphicStyle?> layers) {
  final s = NeumorphicStyle.layered(layers);
  return NeumorphicStyle(
    backgroundColor: s.backgroundColor,
    sideColor: s.sideColor,
    side: s.side,
    shape: s.shape,
    borderRadius: s.borderRadius,
    corners: s.corners,
    padding: s.padding,
    depth: s.depth,
    shadows: s.shadows,
    slots: s.slots,
  );
}

/// The largest width that [look] allows for a component that is at most [most] wide by itself.
double neumorphicMostWidth(RawStyleOf look, double most) =>
    neumorphicSizeConstraints(look, BoxConstraints(maxWidth: most)).maxWidth;

/// The size [base] with the sizes of [look].
Size neumorphicSizeOf(RawStyleOf look, Size base) =>
    neumorphicSizeConstraints(look).normalize().constrain(base);

/// The [style] without its sizes, for the row round a control that has these sizes.
NeumorphicStyle? neumorphicUnsized(NeumorphicStyle? style) => style == null
    ? null
    : NeumorphicStyle(
        backgroundColor: style.backgroundColor,
        foregroundColor: style.foregroundColor,
        iconColor: style.iconColor,
        sideColor: style.sideColor,
        overlayColor: style.overlayColor,
        side: style.side,
        shape: style.shape,
        borderRadius: style.borderRadius,
        corners: style.corners,
        padding: style.padding,
        alignment: style.alignment,
        textStyle: style.textStyle,
        iconSize: style.iconSize,
        mouseCursor: style.mouseCursor,
        depth: style.depth,
        shadows: style.shadows,
        tapTargetSize: style.tapTargetSize,
        motion: style.motion,
        backgroundBuilder: style.backgroundBuilder,
        foregroundBuilder: style.foregroundBuilder,
        slots: style.slots,
      );

/// The sizes of [look] as constraints; null if it has none.
BoxConstraints? neumorphicGivenSize(RawStyleOf look) =>
    look.fixedSize == null &&
        look.minimumSize == null &&
        look.maximumSize == null
    ? null
    : neumorphicSizeConstraints(look);

/// The [child] in the sizes of [look].
Widget neumorphicSized(RawStyleOf look, Widget child) =>
    look.fixedSize == null &&
        look.minimumSize == null &&
        look.maximumSize == null
    ? child
    : ConstrainedBox(
        constraints: neumorphicSizeConstraints(look),
        child: child,
      );
