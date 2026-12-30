import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corner.dart';

/// The styles of a component for its [states]: [own] first, then that of its
/// component theme. What neither sets is null, and the component uses its
/// default. For Frosted's own components.
@immutable
class FrostedStyleLayers {
  /// The styles [own] and [theme] for [states]. [look] is the theme for their
  /// `corners`.
  const FrostedStyleLayers(
    this.own,
    this.theme, [
    this.states = const <WidgetState>{},
    this.look,
  ]);

  /// The style of the widget.
  final FrostedStyle? own;

  /// The style from the component theme.
  final FrostedStyle theme;

  /// The states of the component.
  final Set<WidgetState> states;

  /// The theme for the `corners` of a style; null uses none.
  final FrostedThemeData? look;

  /// The same styles for other [states].
  FrostedStyleLayers at(Set<WidgetState> states) =>
      FrostedStyleLayers(own, theme, states, look);

  /// Whether both styles are empty.
  bool get isEmpty => (own?.isEmpty ?? true) && theme.isEmpty;

  T? _first<T>(WidgetStateProperty<T?>? Function(FrostedStyle style) slot) =>
      FrostedStyle.first([own, theme], slot, states);

  /// The background colour.
  Color? get fill => _first((s) => s.backgroundColor);

  /// The colour of the text and the icons.
  Color? get foreground => _first((s) => s.foregroundColor);

  /// The colour of the border.
  Color? get edge => _first((s) => s.sideColor);

  /// The colour over the background.
  Color? get overlay => _first((s) => s.overlayColor);

  /// The border.
  BorderSide? get side => _first((s) => s.side);

  /// The shape.
  OutlinedBorder? get shape => _first((s) => s.shape);

  /// The corner radii.
  BorderRadiusGeometry? get borderRadius => _first((s) => s.borderRadius);

  /// The [shape], or a rectangle with the [borderRadius], or null.
  OutlinedBorder? get outline {
    final s = shape;
    if (s != null) return s;
    final r = borderRadius;
    return r == null ? null : RoundedRectangleBorder(borderRadius: r);
  }

  /// The shadows.
  List<BoxShadow>? get shadows => _first((s) => s.shadows);

  /// How strong the default shadows are: 1 is the default, and 0 is flat.
  double? get depth => _first((s) => s.depth);

  /// The [shadows] of the style, or those in [look] with its [depth].
  List<BoxShadow> lift(List<BoxShadow> look) {
    final d = depth;
    return shadows ?? (d == null ? look : frostedAtDepth(look, d));
  }

  /// The corners, each with a step of the scale.
  RawCorners? get corners => _first((s) => s.corners);

  /// The shape that a style gives a component whose own is [knob]: its [shape],
  /// or else its [corners], where those that it leaves out stay as they were;
  /// null without either.
  ///
  /// For a segment, [starts] and [ends] say whether it is at an end of the row,
  /// because only those corners change.
  ///
  /// A theme can limit round ends ([FrostedRoundEnds.heldRoundEnds]), but not
  /// those of a component that is [alwaysRound], as a switch.
  OutlinedBorder? given(
    OutlinedBorder knob, {
    double? own,
    bool starts = true,
    bool ends = true,
    bool alwaysRound = false,
  }) {
    final given = outline;
    if (given != null) return given;
    final t = look;
    final override = _sides(corners, starts: starts, ends: ends);
    if (t == null) return null;
    if (override == null || override.isEmpty) {
      return knob is StadiumBorder && !alwaysRound ? t.heldRoundEnds : null;
    }
    final step = frostedStepOf(knob);
    final scale = t.shapeScheme.corners;
    final at = own ?? t.corner(step, frostedCornerOf(knob) ?? 0);
    return _at(scale, step, at).borderOf(_held(override, step));
  }

  /// The shape of something inside a component at a distance of [by], as a row
  /// in a menu, so that its corners fit those round it.
  ///
  /// [tops], [bottoms], [starts] and [ends] say at which sides it is; its other
  /// corners stay as [own]. [height] is its height, for round ends. Null when
  /// the style changes nothing.
  OutlinedBorder? within(
    OutlinedBorder knob, {
    required double own,
    required double by,
    bool tops = true,
    bool bottoms = true,
    bool starts = true,
    bool ends = true,
    double? height,
    TextDirection direction = TextDirection.ltr,
    bool alwaysRound = false,
  }) {
    final t = look;
    var given = outline;
    if (given == null &&
        t != null &&
        (corners?.isEmpty ?? true) &&
        knob is StadiumBorder &&
        !alwaysRound) {
      final most = t.shapeScheme.corners.fullMaxRadius;
      if (most != null) {
        given = RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(most),
        );
        own = math.min(own, math.max(0, most - by));
      }
    }
    if (given != null) {
      return _nestedIn(
        given,
        by: by,
        own: own,
        height: height,
        direction: direction,
        tops: tops,
        bottoms: bottoms,
        starts: starts,
        ends: ends,
      );
    }
    if (t == null) return null;
    final override = _sides(
      corners,
      tops: tops,
      bottoms: bottoms,
      starts: starts,
      ends: ends,
    );
    if (override == null || override.isEmpty) return null;
    final step = frostedStepOf(knob);
    final s = t.shapeScheme.corners;
    double less(double r) => math.max(0, r - by);
    final inner = s.copyWith(
      extraSmall: less(s.extraSmall),
      small: less(s.small),
      medium: less(s.medium),
      large: less(s.large),
      extraLarge: less(s.extraLarge),
    );
    return _at(inner, step, own).borderOf(_held(override, step));
  }

  // [given] [by] less on the named sides' corners, [own] on the others; its
  // side left to the piece.
  static OutlinedBorder? _nestedIn(
    OutlinedBorder given, {
    required double by,
    required double own,
    required double? height,
    required TextDirection direction,
    required bool tops,
    required bool bottoms,
    required bool starts,
    required bool ends,
  }) {
    final all = tops && bottoms && starts && ends;
    if (all) return around(given, -by)?.copyWith(side: BorderSide.none);
    final BorderRadius radii;
    switch (given) {
      case RoundedRectangleBorder(:final borderRadius) ||
          RoundedSuperellipseBorder(:final borderRadius) ||
          BeveledRectangleBorder(:final borderRadius) ||
          ContinuousRectangleBorder(:final borderRadius):
        radii = borderRadius.resolve(direction);
      case StadiumBorder() || CircleBorder() when height != null:
        radii = BorderRadius.circular(height / 2 + by);
      default:
        // An outline drawn otherwise (an app's own border): the piece keeps
        // its own.
        return null;
    }
    final lefts = direction == TextDirection.ltr ? starts : ends;
    final rights = direction == TextDirection.ltr ? ends : starts;
    final mine = Radius.circular(own);
    // A square corner stays square.
    Radius less(Radius r) => Radius.elliptical(
      r.x == 0 ? 0 : math.max(0, r.x - by),
      r.y == 0 ? 0 : math.max(0, r.y - by),
    );
    Radius at(Radius r, bool side, bool edge) => side && edge ? less(r) : mine;
    final mixed = BorderRadius.only(
      topLeft: at(radii.topLeft, tops, lefts),
      topRight: at(radii.topRight, tops, rights),
      bottomLeft: at(radii.bottomLeft, bottoms, lefts),
      bottomRight: at(radii.bottomRight, bottoms, rights),
    );
    return switch (given) {
      RoundedSuperellipseBorder() => RoundedSuperellipseBorder(
        borderRadius: mixed,
      ),
      BeveledRectangleBorder() => BeveledRectangleBorder(borderRadius: mixed),
      ContinuousRectangleBorder() => ContinuousRectangleBorder(
        borderRadius: mixed,
      ),
      _ => RoundedRectangleBorder(borderRadius: mixed),
    };
  }

  // [given] over [step] on every corner it leaves out, drawn as given.
  static RawCorners _held(RawCorners given, RawCorner step) =>
      given.over(RawCorners.all(step));

  // [scale] with [step] at [at]: a part's own corner where it is not its
  // step's.
  static RawCornerScale _at(RawCornerScale scale, RawCorner step, double at) =>
      switch (step) {
        RawCorner.extraSmall => scale.copyWith(extraSmall: at),
        RawCorner.small => scale.copyWith(small: at),
        RawCorner.medium => scale.copyWith(medium: at),
        RawCorner.large => scale.copyWith(large: at),
        RawCorner.extraLarge => scale.copyWith(extraLarge: at),
        RawCorner.none || RawCorner.full => scale,
      };

  // The corners of [c] on the sides named, the others left to the part.
  static RawCorners? _sides(
    RawCorners? c, {
    bool starts = true,
    bool ends = true,
    bool tops = true,
    bool bottoms = true,
  }) => c == null
      ? null
      : RawCorners(
          topStart: starts && tops ? c.topStart : null,
          topEnd: ends && tops ? c.topEnd : null,
          bottomStart: starts && bottoms ? c.bottomStart : null,
          bottomEnd: ends && bottoms ? c.bottomEnd : null,
        );

  /// The padding.
  EdgeInsetsGeometry? get padding => _first((s) => s.padding);

  /// The smallest size.
  Size? get minimumSize => _first((s) => s.minimumSize);

  /// The size.
  Size? get fixedSize => _first((s) => s.fixedSize);

  /// The largest size.
  Size? get maximumSize => _first((s) => s.maximumSize);

  /// The text style.
  TextStyle? get textStyle => _first((s) => s.textStyle);

  /// The size of the icons.
  double? get iconSize => _first((s) => s.iconSize);

  /// The shape of the component: that of the style, or else [knob] in the scale
  /// of the theme ([moved]). Null means round ends. For [alwaysRound] see
  /// [given].
  OutlinedBorder? cut(
    OutlinedBorder knob, {
    bool corners = true,
    bool alwaysRound = false,
  }) {
    final t = look;
    final shape =
        (corners ? given(knob, alwaysRound: alwaysRound) : outline) ??
        (t == null ? knob : moved(t, knob));
    return shape is StadiumBorder ? null : shape;
  }

  /// The shape [knob] with the corner radius of the theme [t]
  /// ([FrostedThemeData.corner]).
  static OutlinedBorder moved(FrostedThemeData t, OutlinedBorder knob) {
    final r = frostedCornerOf(knob);
    if (r == null || knob is! RoundedRectangleBorder) return knob;
    return knob.copyWith(
      borderRadius: BorderRadius.circular(t.corner(frostedStepOf(knob), r)),
    );
  }

  /// The radii of [FrostedCorners.medium] and [FrostedCorners.large], from
  /// which the corners of a surface are counted.
  static const double stockMedium = 18, stockLarge = 22;

  /// The shape and the corner radius of a surface that has the radius [look] by
  /// default: from the style, or else with the difference between [step] and
  /// [stock] added. A plain rounded corner gives a null shape.
  (OutlinedBorder?, double) surface(
    OutlinedBorder step,
    double stock,
    double look,
  ) {
    final own = outline;
    if (own != null) return (own, radiusOf(own, 0, look));
    final cornered = given(step, own: look);
    if (cornered != null) return (cornered, look);
    final r = frostedCornerOf(step);
    if (r == null) return (step, look);
    final at = math.max(0.0, look + r - stock);
    final corners = BorderRadius.circular(at);
    return switch (step) {
      RoundedRectangleBorder() => (null, at),
      final RoundedSuperellipseBorder b => (
        b.copyWith(borderRadius: corners),
        at,
      ),
      final BeveledRectangleBorder b => (b.copyWith(borderRadius: corners), at),
      final ContinuousRectangleBorder b => (
        b.copyWith(borderRadius: corners * 2.3),
        at,
      ),
      _ => (step, at),
    };
  }

  /// The corner radius of [cut] at [height], as for a focus ring; [look] when
  /// it has none.
  static double radiusOf(OutlinedBorder? cut, double height, double look) =>
      switch (cut) {
        null => look,
        RoundedRectangleBorder(:final borderRadius) ||
        RoundedSuperellipseBorder(:final borderRadius) ||
        BeveledRectangleBorder(
          :final borderRadius,
        ) => borderRadius.resolve(TextDirection.ltr).topLeft.x,
        StadiumBorder() || CircleBorder() => height / 2,
        RawCornerBorder(full: true, :final maxRadius?) => math.min(
          height / 2,
          maxRadius,
        ),
        _ => look,
      };

  /// The shape [cut] made larger by [by], or smaller by a negative one, for
  /// what is round it, so that the corners fit each other.
  static OutlinedBorder? around(OutlinedBorder? cut, double by) {
    BorderRadiusGeometry grow(BorderRadiusGeometry radius) {
      final r = radius.resolve(TextDirection.ltr);
      Radius moved(Radius x) => Radius.elliptical(
        RawCornerBorder.outsetRadius(x.x, by),
        RawCornerBorder.outsetRadius(x.y, by),
      );
      return BorderRadius.only(
        topLeft: moved(r.topLeft),
        topRight: moved(r.topRight),
        bottomLeft: moved(r.bottomLeft),
        bottomRight: moved(r.bottomRight),
      );
    }

    return switch (cut) {
      null => null,
      final RoundedRectangleBorder b => b.copyWith(
        borderRadius: grow(b.borderRadius),
      ),
      final RoundedSuperellipseBorder b => b.copyWith(
        borderRadius: grow(b.borderRadius),
      ),
      final BeveledRectangleBorder b => b.copyWith(
        borderRadius: grow(b.borderRadius),
      ),
      // An app's corners: concentric as ui_core draws them, a square corner
      // staying square.
      final RawCornerBorder b => b.outset(EdgeInsets.all(by)),
      _ => cut,
    };
  }

  /// The colour and the width of the border: from [side], or else [edge] or
  /// [look] with [width].
  (Color?, EdgeInsets) edgeOf(Color? look, double width) {
    final side = this.side;
    if (side != null) {
      return side.style == BorderStyle.none || side.width <= 0
          ? (null, EdgeInsets.zero)
          : (side.color, EdgeInsets.all(side.width));
    }
    return (edge ?? look, EdgeInsets.all(width));
  }

  /// The text style [look] with the [foreground] and the [textStyle] of the
  /// style.
  TextStyle resolveTextStyle(TextStyle look) {
    final ink = foreground;
    final own = textStyle;
    final coloured = ink == null ? look : look.copyWith(color: ink);
    return own == null ? coloured : coloured.merge(own);
  }

  /// Gives [child] the size of the style, as Flutter's `ButtonStyle` does:
  /// [fixedSize], or at least [minimumSize] and at most [maximumSize]. The tap
  /// target keeps its own size.
  Widget sized(Widget child) {
    final constraints = sizeConstraints;
    if (constraints == null) return child;
    return ConstrainedBox(constraints: constraints, child: child);
  }

  /// The constraints for [sized]; null when the style has no size.
  BoxConstraints? get sizeConstraints {
    final fixed = fixedSize;
    final least = minimumSize;
    final most = maximumSize;
    if (fixed == null && least == null && most == null) return null;
    double? fixedOf(double? v) => v == null || v.isInfinite ? null : v;
    final fw = fixedOf(fixed?.width), fh = fixedOf(fixed?.height);
    return BoxConstraints(
      minWidth: fw ?? least?.width ?? 0,
      minHeight: fh ?? least?.height ?? 0,
      maxWidth: fw ?? most?.width ?? double.infinity,
      maxHeight: fh ?? most?.height ?? double.infinity,
    );
  }

  /// The height of a control: that of [fixedSize] or [minimumSize], or else
  /// [look], and at most that of [maximumSize].
  double heightOr(double look) {
    final fixed = fixedSize?.height;
    var h = fixed != null && fixed.isFinite
        ? fixed
        : minimumSize?.height ?? look;
    final most = maximumSize?.height;
    if (most != null) h = math.min(h, most);
    return h;
  }

  /// The constraints of a text field: [fixedSize], or at least [minimumSize] or
  /// [minHeight] and at most [maximumSize].
  BoxConstraints constraintsOr(double minHeight) {
    double? finite(double? v) => v == null || v.isInfinite ? null : v;
    final fw = finite(fixedSize?.width), fh = finite(fixedSize?.height);
    final least = minimumSize, most = maximumSize;
    final maxWidth = fw ?? most?.width ?? double.infinity;
    final maxHeight = fh ?? most?.height ?? double.infinity;
    // A maximum under the look's least height lowers the least to it.
    return BoxConstraints(
      minWidth: math.min(fw ?? least?.width ?? 0, maxWidth),
      maxWidth: maxWidth,
      minHeight: math.min(fh ?? least?.height ?? minHeight, maxHeight),
      maxHeight: maxHeight,
    );
  }

  /// The [padding] in the reading [direction].
  EdgeInsets? paddingIn(TextDirection direction) =>
      _first((s) => s.padding)?.resolve(direction);
}

/// What a style sets for the text and the icons in a component, which
/// [FrostedStyled] hands down to them. What is null stays as it is.
class FrostedPartContentStyle extends InheritedWidget {
  /// Sets [textStyle], [iconColor] and [iconSize] for [child].
  const FrostedPartContentStyle({
    super.key,
    this.textStyle,
    this.iconColor,
    this.iconSize,
    required super.child,
  });

  /// The text style, with the colour of the style.
  final TextStyle? textStyle;

  /// The colour of the icons.
  final Color? iconColor;

  /// The size of the icons.
  final double? iconSize;

  /// The nearest one; null when no style above sets anything.
  static FrostedPartContentStyle? maybeOf(BuildContext context) {
    final ink = context
        .dependOnInheritedWidgetOfExactType<FrostedPartContentStyle>();
    if (ink == null ||
        ink.textStyle == null &&
            ink.iconColor == null &&
            ink.iconSize == null) {
      return null;
    }
    return ink;
  }

  /// The text style [look] with that of the nearest one.
  static TextStyle textStyleOf(BuildContext context, TextStyle look) {
    final asked = maybeOf(context)?.textStyle;
    return asked == null ? look : look.merge(asked);
  }

  @override
  bool updateShouldNotify(FrostedPartContentStyle oldWidget) =>
      textStyle != oldWidget.textStyle ||
      iconColor != oldWidget.iconColor ||
      iconSize != oldWidget.iconSize;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('iconColor', iconColor, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null));
  }
}

/// Draws a component with its styles in [layers]: its own first, then that of
/// its component theme, for its [states].
///
/// The background, the border, the shape and the shadows are drawn round the
/// whole component, and the text and icons in it get the colours and sizes.
/// [FrostedStyled.surface] is for a component that draws a surface itself,
/// which gets them instead. Without a style nothing changes.
///
/// ```dart
/// FrostedStyled(layers: [FrostedStyle(backgroundColor: WidgetStatePropertyAll(Color(0x143A5BD9)))], child: Text('Draft'))
/// ```
class FrostedStyled extends StatelessWidget {
  /// Draws [child] with [layers].
  const FrostedStyled({
    super.key,
    required this.layers,
    required this.child,
    this.states = const <WidgetState>{},
  }) : isSurface = false;

  /// Draws [child] with [layers], which change the surface that it draws itself
  /// ([FrostedPartSurface]).
  const FrostedStyled.surface({
    super.key,
    required this.layers,
    required this.child,
    this.states = const <WidgetState>{},
  }) : isSurface = true;

  /// Whether the component draws a surface itself.
  final bool isSurface;

  /// The style of the component, then that of its theme.
  final List<FrostedStyle?> layers;

  /// The states of the component.
  final Set<WidgetState> states;

  /// The component.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // A part inside one whose style goes to its faces keeps its own faces.
    final inner = FrostedPartSurface.offeredTo(context) != null;
    final built = _build(context);
    return inner ? FrostedPartSurface.taken(child: built) : built;
  }

  Widget _build(BuildContext context) {
    if (layers.every((l) => l == null || l.isEmpty)) {
      // A part inside a styled one sets its own words as it does unstyled.
      return FrostedPartContentStyle.maybeOf(context) == null
          ? child
          : FrostedPartContentStyle(child: child);
    }
    final t = context.frostedTheme;
    final look = FrostedStyleOf(layers, states);
    Widget out = child;
    final ink = look.foregroundColor;
    final words = look.textStyle;
    final glyph = look.iconColor ?? ink;
    final size = look.iconSize;
    final asked = ink == null && words == null
        ? null
        : (words ?? const TextStyle()).copyWith(color: ink);
    out = FrostedPartContentStyle(
      textStyle: asked,
      iconColor: glyph,
      iconSize: size,
      child: out,
    );
    if (asked != null) out = DefaultTextStyle.merge(style: asked, child: out);
    if (glyph != null || size != null) {
      out = IconTheme.merge(
        data: IconThemeData(color: glyph, size: size),
        child: out,
      );
    }
    final direction = Directionality.of(context);
    final padding = look.padding(direction);
    final depth = look.depth;
    if (isSurface) {
      final radius = look.borderRadius;
      out = FrostedPartSurface(
        fill: look.backgroundColor,
        overlay: FrostedStyle.first(layers, (s) => s.overlayColor, states),
        edge: look.sideColor,
        side: look.side,
        shape: look.shape,
        borderRadius: radius,
        corners: look.corners,
        shadows: look.shadows,
        depth: depth,
        padding: padding,
        child: out,
      );
    } else {
      // The part's own outermost faces take the relief the style asks.
      if (depth != null) out = FrostedPartSurface(depth: depth, child: out);
      if (padding != null) out = Padding(padding: padding, child: out);
    }
    final fill = isSurface ? null : look.backgroundColor;
    final edge = look.sideColor;
    final side = isSurface
        ? null
        : look.side ?? (edge == null ? null : BorderSide(color: edge));
    final corners = isSurface ? null : look.corners;
    final radius = isSurface ? null : look.borderRadius;
    final shape = isSurface
        ? null
        : look.shape ??
              (radius != null
                  ? RoundedRectangleBorder(borderRadius: radius)
                  : corners == null
                  ? null
                  : t.shapeScheme.corners.borderOf(corners));
    final shadows = isSurface ? null : look.shadows;
    if (fill != null || side != null || shape != null || shadows != null) {
      final outline = shape ?? const RoundedRectangleBorder();
      out = DecoratedBox(
        decoration: RawShapeDecoration(
          color: fill,
          shadows: shadows,
          shape: side == null ? outline : outline.copyWith(side: side),
        ),
        child: out,
      );
    }
    final fixed = look.fixedSize;
    final least = look.minimumSize;
    final most = look.maximumSize;
    if (fixed != null || least != null || most != null) {
      out = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: fixed?.width ?? least?.width ?? 0,
          minHeight: fixed?.height ?? least?.height ?? 0,
          maxWidth: fixed?.width ?? most?.width ?? double.infinity,
          maxHeight: fixed?.height ?? most?.height ?? double.infinity,
        ),
        child: out,
      );
    }
    return out;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<FrostedStyle?>('layers', layers))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(FlagProperty('isSurface', value: isSurface, ifTrue: 'surface'));
  }
}

/// The [shadows] at another [depth]: 1 leaves them, 0 draws none, and more than
/// 1 makes them larger.
List<BoxShadow> frostedAtDepth(List<BoxShadow> shadows, double depth) {
  if (depth <= 0) return const <BoxShadow>[];
  if (depth == 1) return shadows;
  return [
    for (final s in shadows)
      depth < 1
          ? s.copyWith(color: s.color.withValues(alpha: s.color.a * depth))
          : s.copyWith(
              offset: s.offset * depth,
              blurRadius: s.blurRadius * depth,
            ),
  ];
}

/// Hands the style of a component to the surface that it draws
/// ([FrostedStyled.isSurface]), which is the outermost [FrostedGlass]. What is
/// null stays as it is, and the surfaces inside keep their own. For Frosted's
/// own components.
class FrostedPartSurface extends InheritedWidget {
  /// Hands a style to the outermost surface in the child.
  const FrostedPartSurface({
    super.key,
    this.fill,
    this.overlay,
    this.edge,
    this.side,
    this.shape,
    this.borderRadius,
    this.corners,
    this.shadows,
    this.depth,
    this.padding,
    required super.child,
  }) : taken = false;

  /// Marks the surfaces in the child as inside one that already has the style.
  const FrostedPartSurface.taken({super.key, required super.child})
    : fill = null,
      overlay = null,
      edge = null,
      side = null,
      shape = null,
      borderRadius = null,
      corners = null,
      shadows = null,
      depth = null,
      padding = null,
      taken = true;

  /// The background colour.
  final Color? fill;

  /// The colour over the background.
  final Color? overlay;

  /// The colour of the border, with its width as it was.
  final Color? edge;

  /// The border.
  final BorderSide? side;

  /// The shape.
  final OutlinedBorder? shape;

  /// The corner radii, without a [shape].
  final BorderRadiusGeometry? borderRadius;

  /// The corners in the scale of the theme, without a [shape] or a
  /// [borderRadius].
  final RawCorners? corners;

  /// The shadows.
  final List<BoxShadow>? shadows;

  /// How strong the default shadows are, without [shadows] ([frostedAtDepth]).
  final double? depth;

  /// The padding.
  final EdgeInsets? padding;

  /// Whether a surface above already has the style.
  final bool taken;

  /// The style for the surface at [context]; null when there is none or a
  /// surface above has it.
  static FrostedPartSurface? offeredTo(BuildContext context) {
    final f = context.dependOnInheritedWidgetOfExactType<FrostedPartSurface>();
    return f == null || f.taken ? null : f;
  }

  /// The shape in the scale of the theme [t]; null keeps that of the surface.
  OutlinedBorder? outlineIn(FrostedThemeData t) {
    if (shape case final s?) return s;
    if (borderRadius case final r?) {
      return RoundedRectangleBorder(borderRadius: r);
    }
    if (corners case final c?) return t.shapeScheme.corners.borderOf(c);
    return null;
  }

  @override
  bool updateShouldNotify(FrostedPartSurface oldWidget) =>
      taken != oldWidget.taken ||
      fill != oldWidget.fill ||
      overlay != oldWidget.overlay ||
      edge != oldWidget.edge ||
      side != oldWidget.side ||
      shape != oldWidget.shape ||
      borderRadius != oldWidget.borderRadius ||
      corners != oldWidget.corners ||
      !listEquals(shadows, oldWidget.shadows) ||
      depth != oldWidget.depth ||
      padding != oldWidget.padding;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('taken', value: taken, ifTrue: 'taken'))
      ..add(ColorProperty('fill', fill, defaultValue: null))
      ..add(ColorProperty('overlay', overlay, defaultValue: null))
      ..add(ColorProperty('edge', edge, defaultValue: null))
      ..add(DiagnosticsProperty<BorderSide>('side', side, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>(
          'borderRadius',
          borderRadius,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawCorners>('corners', corners, defaultValue: null),
      )
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(DoubleProperty('depth', depth, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsets>('padding', padding, defaultValue: null),
      );
  }
}

/// The width of the border [side], 0 for none.
double frostedSideWidth(BorderSide? side) =>
    side == null || side.style == BorderStyle.none ? 0 : side.width;

/// The shape for what is inside a component with a style, as the rows of a
/// menu, so that its corners fit those round it ([FrostedStyleLayers.within]).
/// A shape in the style of the row itself comes first.
class FrostedNested extends InheritedWidget {
  /// Sets the shape in the child.
  const FrostedNested({super.key, required this.outline, required super.child});

  /// The shape; null leaves it as it is.
  final OutlinedBorder? outline;

  /// The shape from the nearest one; null without one.
  static OutlinedBorder? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedNested>()?.outline;

  /// Makes the shape for [child] smaller by [by], for what is further inside.
  static Widget inset(BuildContext context, double by, Widget child) {
    final o = of(context);
    if (o == null || by == 0) return child;
    return FrostedNested(
      outline: FrostedStyleLayers.around(o, -by),
      child: child,
    );
  }

  @override
  bool updateShouldNotify(FrostedNested oldWidget) =>
      oldWidget.outline != outline;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<OutlinedBorder>(
        'outline',
        outline,
        defaultValue: null,
      ),
    );
  }
}
