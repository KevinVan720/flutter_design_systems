import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face.dart';
import '../components/text-field/text_field.dart' show LedgerTextField;
import '../theme.dart';
import 'corners.dart';

/// What the components read from a [LedgerStyle].
extension LedgerStyled on RawStyleOf {
  /// Whether nothing is set.
  bool get isBare => layers.every((l) => l == null);

  // The states that speak for themselves: their rim keeps its own colour
  // under a plain side or edge an app gives.
  static const Set<WidgetState> _speaking = {
    WidgetState.error,
    WidgetState.disabled,
  };

  // Whether this is an error or disabled state and [slot] reads here as it
  // does at rest: a plain value the app gave for every state, as Material's
  // InputDecorator takes a plain border with no error border of its own.
  bool _plainIn(Object? Function(RawStyleOf s) slot) =>
      states.any(_speaking.contains) &&
      slot(RawStyleOf(layers, states.difference(_speaking))) == slot(this);

  /// The border [side], in the colour [own] of an error or a disabled control
  /// unless the style sets one for that state. Null without a [side].
  BorderSide? sideOver(Color own) {
    final given = side;
    if (given == null) return null;
    return _plainIn((s) => s.side) ? given.copyWith(color: own) : given;
  }

  /// The border's colour, [own] for an error or a disabled control unless the
  /// style sets one for that state.
  Color edgeOver(Color own) {
    final given = sideColor;
    if (given == null || _plainIn((s) => s.sideColor)) return own;
    return given;
  }

  /// [face] with this style over it; a [nested] one keeps its corners.
  LedgerSurfaceStyle dress(LedgerSurfaceStyle face, {bool nested = false}) {
    if (isBare) return face;
    final g = face.decoration;
    final corners = shape;
    final given = borderRadius;
    final shapeSide = corners == null || corners.side == BorderSide.none
        ? null
        : corners.side;
    final width = g.border is Border ? (g.border! as Border).top.width : 1.0;
    // The face's own rim in its present state: an error's or a disabled
    // part's colour outlasts a plain side or edge ([sideOver], [edgeOver]).
    final own = g.border is Border ? (g.border! as Border).top.color : null;
    final rule = own != null && side != null
        ? sideOver(own)
        : side ?? shapeSide;
    final ink = own != null && sideColor != null ? edgeOver(own) : sideColor;
    final BoxBorder? border = rule != null
        ? Border.fromBorderSide(rule)
        : ink != null
        ? Border.all(color: ink, width: width)
        : g.border;
    final paper = backgroundColor ?? g.color;
    final wash = overlayColor?.resolve(states);
    final circle = !nested && corners is CircleBorder;
    final radius = nested
        ? null
        : corners == null
        ? given
        : ledgerCorners(corners);
    return LedgerSurfaceStyle(
      foregroundColor: foregroundColor ?? face.foregroundColor,
      quiet: face.quiet,
      rule: face.rule == null ? null : (foregroundColor ?? face.rule),
      decoration: RawBoxDecoration(
        color: wash == null
            ? paper
            : Color.alphaBlend(wash, paper ?? const Color(0x00000000)),
        image: g.image,
        border: border,
        borderRadius: circle
            ? null
            : radius ??
                  (nested || (corners == null && given == null)
                      ? g.borderRadius
                      : null),
        boxShadow: lift(g.boxShadow),
        gradient: g.gradient,
        backgroundBlendMode: g.backgroundBlendMode,
        shape: circle
            ? BoxShape.circle
            : radius != null
            ? BoxShape.rectangle
            : g.shape,
      ),
    );
  }

  /// A background with this style over it.
  BoxDecoration paper(BoxDecoration paper) => isBare
      ? paper
      : dress(
          LedgerSurfaceStyle(
            foregroundColor: const Color(0x00000000),
            decoration: paper,
          ),
        ).decoration;

  /// [own] with this style's sizes over it.
  BoxConstraints sized(BoxConstraints own) {
    final fixed = fixedSize, least = minimumSize, most = maximumSize;
    if (fixed == null && least == null && most == null) return own;
    double lo(double own, double? fix, double? min) =>
        fix != null && fix.isFinite ? fix : math.max(own, min ?? 0);
    double hi(double own, double? fix, double? max, double lo) =>
        fix != null && fix.isFinite
        ? fix
        : math.max(lo, max != null && max.isFinite ? math.min(own, max) : own);
    final minW = lo(own.minWidth, fixed?.width, least?.width);
    final minH = lo(own.minHeight, fixed?.height, least?.height);
    return BoxConstraints(
      minWidth: minW,
      maxWidth: hi(own.maxWidth, fixed?.width, most?.width, minW),
      minHeight: minH,
      maxHeight: hi(own.maxHeight, fixed?.height, most?.height, minH),
    );
  }

  /// The shadows: this style's, or [own] multiplied by [depth].
  List<BoxShadow>? lift(List<BoxShadow>? own) {
    final given = shadows;
    if (given != null) return given;
    final k = depth;
    if (k == null || own == null || k == 1) return own;
    if (k <= 0) return const [];
    return [
      for (final s in own)
        BoxShadow(
          color: s.color.withValues(alpha: math.min(1, s.color.a * k)),
          offset: s.offset * k,
          blurRadius: s.blurRadius * k,
          spreadRadius: s.spreadRadius * k,
          blurStyle: s.blurStyle,
        ),
    ];
  }

  /// [child] in this style's sizes.
  Widget bounded(Widget child) {
    if (fixedSize == null && minimumSize == null && maximumSize == null) {
      return child;
    }
    return ConstrainedBox(
      constraints: sized(const BoxConstraints()),
      child: child,
    );
  }

  /// [base] with this style's text style and colour over it.
  TextStyle textStyleOver(TextStyle base) {
    final over = textStyle;
    final ink = foregroundColor;
    final merged = over == null ? base : base.merge(over);
    return ink == null ? merged : merged.copyWith(color: ink);
  }

  /// [base] with this style's text style over it, in [color].
  TextStyle textStyleIn(TextStyle base, Color color) {
    final over = textStyle;
    return (over == null ? base : base.merge(over)).copyWith(color: color);
  }

  /// [t] with this style's colours, for a chart.
  LedgerThemeData themeOver(LedgerThemeData t) {
    final ink = foregroundColor,
        rule = sideColor,
        paper = backgroundColor,
        words = textStyle;
    if (ink == null && rule == null && paper == null && words == null) {
      return t;
    }
    return t.copyWith(
      textPrimary: ink,
      hairline: rule,
      background: paper,
      meta: words == null ? null : t.meta.merge(words),
    );
  }

  /// [child] with this style's padding, sizes, background and icon size.
  Widget framed(LedgerThemeData t, TextDirection direction, Widget child) {
    var out = child;
    if (iconSize case final size?) {
      out = IconTheme.merge(
        data: IconThemeData(size: size),
        child: out,
      );
    }
    if (padding(direction) case final room?) {
      out = Padding(padding: room, child: out);
    }
    final cornered = ledgerGivesCorners(this);
    final edgeLine = side;
    if (backgroundColor != null ||
        edgeLine != null ||
        shadows != null ||
        cornered) {
      out = DecoratedBox(
        decoration: RawBoxDecoration(
          color: backgroundColor,
          borderRadius: cornered ? ledgerRadius(t, this, RawCorner.none) : null,
          border: edgeLine == null ? null : Border.fromBorderSide(edgeLine),
          boxShadow: lift(null),
        ),
        child: out,
      );
    }
    return bounded(out);
  }
}

/// [style] over [theme]; either can be null.
RawStyle? ledgerLayered(RawStyle? style, RawStyle? theme) =>
    style == null ? theme : style.merge(theme);

/// The corners of [shape]; null if it is neither a rounded rectangle nor a
/// stadium.
BorderRadiusGeometry? ledgerCorners(OutlinedBorder shape) => switch (shape) {
  RoundedRectangleBorder(:final borderRadius) => borderRadius,
  ContinuousRectangleBorder(:final borderRadius) => borderRadius,
  StadiumBorder() => const BorderRadius.all(Radius.circular(_round)),
  _ => null,
};

// Larger than any face's half height: a stadium's corners.
const double _round = 999;

/// The [height] of a control at the device's text size.
double ledgerGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      LedgerTextField.textStyleOf(context.ledgerTheme),
    );
