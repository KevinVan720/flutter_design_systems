// Where a part reads its style: its own `style:` over its part theme, resolved for its states. Every colour is drawn
// as given: Comic's own inks are flat and opaque, an app's may be anything. Every slot that applies to what a part
// draws resolves as Material's do: the part's `style:`, then its theme style, then Comic's own; with none given each
// helper hands back the part as Comic draws it.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The style of a component in [states]. For each value the first of [layers]
/// that sets it counts.
RawStyleOf comicStyleOf(List<RawStyle?> layers, Set<WidgetState> states) =>
    RawStyleOf(layers, states);

/// [base] with the text style and the text colour of [look] over it.
TextStyle comicTextStyle(TextStyle base, RawStyleOf look) =>
    base.merge(look.textStyle).copyWith(color: look.foregroundColor);

/// The limits for a component's size: at least [least], and the sizes of
/// [look].
BoxConstraints comicSizeBox(RawStyleOf look, Size least) {
  final most = look.maximumSize ?? Size.infinite;
  final fixed = look.fixedSize;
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

/// [side] when it is a finite number; else null.
double? comicFixedSide(double? side) =>
    side != null && side.isFinite ? side : null;

/// [shape] with the outline of [look].
OutlinedBorder comicShapeWith(OutlinedBorder shape, RawStyleOf look) {
  final side = look.side;
  final edge = look.sideColor;
  if (side != null) return shape.copyWith(side: side);
  if (edge != null) {
    return shape.copyWith(side: shape.side.copyWith(color: edge));
  }
  return shape;
}

/// Whether [look] sets a size.
bool comicAsksSize(RawStyleOf look) =>
    look.fixedSize != null ||
    look.minimumSize != null ||
    look.maximumSize != null;

/// [child] with the sizes of [look].
Widget comicSized(RawStyleOf look, Widget child) => comicAsksSize(look)
    ? ConstrainedBox(
        constraints: comicSizeBox(look, look.minimumSize ?? Size.zero),
        child: child,
      )
    : child;

/// [child] with the widths of [look]. Its height stays its own.
Widget comicWidthSized(RawStyleOf look, Widget child) {
  if (!comicAsksSize(look)) return child;
  final widths = comicWidthsOf(look);
  return ConstrainedBox(
    constraints: BoxConstraints(minWidth: widths.min, maxWidth: widths.max),
    child: child,
  );
}

/// The size of a component: [own], or the one that [look] sets.
Size comicSizeOf(RawStyleOf look, Size own) => comicAsksSize(look)
    ? comicSizeBox(
        look,
        look.minimumSize ?? (look.fixedSize == null ? own : Size.zero),
      ).constrain(look.fixedSize ?? own)
    : own;

/// Whether [look] sets the shape or the corners.
bool comicGivesOutline(RawStyleOf look) =>
    look.shape != null || look.borderRadius != null || look.corners != null;

/// [child] with the text style of [look].
Widget comicTextStyled(RawStyleOf look, Widget child) =>
    switch (look.textStyle) {
      final style? => DefaultTextStyle.merge(style: style, child: child),
      null => child,
    };

/// [child] with the icon size of [look].
Widget comicIconSized(RawStyleOf look, Widget child) => switch (look.iconSize) {
  final size? => IconTheme.merge(
    data: IconThemeData(size: size),
    child: child,
  ),
  null => child,
};

/// [child] with the padding of [look].
Widget comicPadded(BuildContext context, RawStyleOf look, Widget child) =>
    switch (look.padding(Directionality.of(context))) {
      final room? => Padding(padding: room, child: child),
      null => child,
    };

/// The width of a component, or its height with [vertical]: [own], or the one
/// that [look] sets.
double comicSideOf(RawStyleOf look, double own, {required bool vertical}) {
  double? side(Size? size) =>
      size == null ? null : (vertical ? size.height : size.width);
  final asked =
      comicFixedSide(side(look.fixedSize)) ?? side(look.minimumSize) ?? own;
  final most = side(look.maximumSize);
  return most != null && most.isFinite ? math.min(asked, most) : asked;
}

/// The smallest and the largest width that [look] sets.
({double min, double max}) comicWidthsOf(RawStyleOf look, {double least = 0}) {
  final fixed = comicFixedSide(look.fixedSize?.width);
  final lo = fixed ?? look.minimumSize?.width ?? least;
  final hi = fixed ?? look.maximumSize?.width ?? double.infinity;
  return (min: lo, max: math.max(lo, hi));
}

/// An outline that already has its colour for the disabled state.
class ComicAnsweredSide extends BorderSide {
  /// [side] with [color].
  ComicAnsweredSide(BorderSide side, Color color)
    : super(
        color: color,
        width: side.width,
        style: side.style,
        strokeAlign: side.strokeAlign,
      );
}

/// The style of the control in a row, such as its checkbox, from the style of
/// the row.
RawStyle comicMarkStyle(RawStyleOf look) => look.freeze().copyWith(
  side: WidgetStateProperty.resolveWith((states) => look.at(states).side),
  sideColor: WidgetStateProperty.resolveWith(
    (states) => look.at(states).sideColor,
  ),
);
