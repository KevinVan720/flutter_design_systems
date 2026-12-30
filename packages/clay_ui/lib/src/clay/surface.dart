/// Claymorphism's surfaces, raised or pressed in.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/focus_glow.dart';
import 'shared/plain_corners.dart';
import 'shared/soft_shapes.dart';
import 'shared/sprites.dart';
import 'theme.dart';

/// How a [ClaySurface] is drawn: its [color], its corners, how high it is
/// ([elevation]), and how far it is pressed or has the focus.
///
/// For most surfaces, use one of its factories: [ClaySurfaceDecoration.raised],
/// [ClaySurfaceDecoration.floating], [ClaySurfaceDecoration.well] or
/// [ClaySurfaceDecoration.flat].
///
/// ```dart
/// ClaySurfaceDecoration.raised(ClayTheme.of(context).colors, radius: ClayTheme.of(context).shapeScheme.corners.large)
/// ```
@immutable
class ClaySurfaceDecoration with Diagnosticable {
  /// A decoration from single values.
  const ClaySurfaceDecoration({
    required this.color,
    required this.shade,
    required this.light,
    this.radius = 16,
    this.elevation = 1,
    this.press = 0,
    this.lift = 0,
    this.focus = 0,
    this.focusColor = const Color(0x00000000),
    @Deprecated(
      'Focus is a soft glow round the part now, not a border inside its edge. '
      'This has no effect.',
    )
    this.focusInset = 1,
    this.lightOpacity = 0.8,
    this.shadeOpacity = 0.3,
    this.shadowOpacity = 0.32,
    this.shape,
    this.side,
    this.shadows,
  });

  /// A raised surface, such as a button or a card; [color] is the theme's by
  /// default.
  factory ClaySurfaceDecoration.raised(
    ClayColors colors, {
    Color? color,
    double radius = 16,
  }) {
    final fill = color ?? colors.clay;
    final night = colors.brightness == Brightness.dark;
    return ClaySurfaceDecoration(
      color: fill,
      shade: colors.shadeOf(fill),
      light: colors.light,
      radius: radius,
      focusColor: colors.focus,
      lightOpacity: night ? 0.16 : 0.85,
      shadeOpacity: night ? 0.55 : (fill == colors.clay ? 0.20 : 0.32),
      shadowOpacity: night ? 0.62 : (fill == colors.clay ? 0.26 : 0.34),
    );
  }

  /// A surface over the page, such as a dialog, a sheet or a menu.
  factory ClaySurfaceDecoration.floating(
    ClayColors colors, {
    Color? color,
    double radius = 32,
  }) => ClaySurfaceDecoration.raised(
    colors,
    color: color,
    radius: radius,
  ).copyWith(elevation: 2);

  /// A recessed surface, such as a field or the track of a slider.
  factory ClaySurfaceDecoration.well(
    ClayColors colors, {
    Color? color,
    double radius = 16,
  }) {
    final night = colors.brightness == Brightness.dark;
    final fill = color ?? colors.well;
    return ClaySurfaceDecoration(
      color: fill,
      shade: color == null ? colors.backgroundShade : colors.shadeOf(fill),
      light: colors.light,
      radius: radius,
      elevation: -1,
      focusColor: colors.focus,
      lightOpacity: night ? 0.06 : 0.75,
      shadeOpacity: night ? 0.75 : 0.22,
      shadowOpacity: 0,
    );
  }

  /// A flat surface, such as a disabled button.
  factory ClaySurfaceDecoration.flat(
    ClayColors colors, {
    Color? color,
    double radius = 16,
  }) => ClaySurfaceDecoration.raised(
    colors,
    color: color,
    radius: radius,
  ).copyWith(elevation: 0.25);

  /// The colour of the surface.
  final Color color;

  /// The colour of the shadows, inside and below.
  final Color shade;

  /// The colour of the light at the edge.
  final Color light;

  /// The corner radius. Half of the shorter side or more makes round ends or a
  /// circle.
  final double radius;

  /// How high the surface is: -1 is recessed, 0 is flat, 1 is raised and 2 is
  /// over the page. Values between them are allowed.
  final double elevation;

  /// How far it is pressed, from 0 to 1.
  final double press;

  /// How far it is raised by a mouse over it, from 0 to 1.
  final double lift;

  /// How much of the keyboard focus it shows, from 0 to 1, as a light in
  /// [focusColor].
  final double focus;

  /// The colour of the light for the keyboard focus.
  final Color focusColor;

  /// Has no effect.
  @Deprecated(
    'Focus is a soft glow round the part now, not a border inside its edge. '
    'This has no effect.',
  )
  final double focusInset;

  /// How strong the light inside its edge is, from 0 to 1.
  final double lightOpacity;

  /// How strong the shadow inside its edge is, from 0 to 1.
  final double shadeOpacity;

  /// How strong the shadow below it is, from 0 to 1.
  final double shadowOpacity;

  /// A shape of your own, in place of the corners with [radius]; null uses
  /// those.
  ///
  /// ```dart
  /// decoration.copyWith(shape: const RoundedSuperellipseBorder(borderRadius: BorderRadiusDirectional.only(topStart: Radius.circular(24), bottomEnd: Radius.circular(24))))
  /// ```
  final OutlinedBorder? shape;

  /// The outline, inside the edge; null uses [ClayThemeData.edge].
  final BorderSide? side;

  /// Shadows of your own in place of the one below the surface; null keeps that
  /// one. The light and the shadow inside the edge stay.
  ///
  /// ```dart
  /// decoration.copyWith(shadows: const [BoxShadow(color: Color(0x33000000), offset: Offset(0, 6), blurRadius: 12)])
  /// ```
  final List<BoxShadow>? shadows;

  /// How far a press or a mouse over it moves the surface.
  double get travel =>
      elevation > 0 ? 1.5 * press - 1.0 * (lift + focus) * (1 - press) : 0;

  /// A copy with the given values replaced.
  ClaySurfaceDecoration copyWith({
    Color? color,
    Color? shade,
    Color? light,
    double? radius,
    double? elevation,
    double? press,
    double? lift,
    double? focus,
    Color? focusColor,
    @Deprecated(
      'Focus is a soft glow round the part now, not a border inside its edge. '
      'This has no effect.',
    )
    double? focusInset,
    double? lightOpacity,
    double? shadeOpacity,
    double? shadowOpacity,
    OutlinedBorder? shape,
    BorderSide? side,
    List<BoxShadow>? shadows,
  }) => ClaySurfaceDecoration(
    color: color ?? this.color,
    shade: shade ?? this.shade,
    light: light ?? this.light,
    radius: radius ?? this.radius,
    elevation: elevation ?? this.elevation,
    press: press ?? this.press,
    lift: lift ?? this.lift,
    focus: focus ?? this.focus,
    focusColor: focusColor ?? this.focusColor,
    focusInset: focusInset ?? this.focusInset,
    lightOpacity: lightOpacity ?? this.lightOpacity,
    shadeOpacity: shadeOpacity ?? this.shadeOpacity,
    shadowOpacity: shadowOpacity ?? this.shadowOpacity,
    shape: shape ?? this.shape,
    side: side ?? this.side,
    shadows: shadows ?? this.shadows,
  );

  /// This decoration in [color], with the shadows of that colour from [colors].
  ClaySurfaceDecoration tinted(ClayColors colors, Color color) =>
      copyWith(color: color, shade: colors.shadeOf(color));

  /// Between [a] and [b] at [t].
  static ClaySurfaceDecoration lerp(
    ClaySurfaceDecoration a,
    ClaySurfaceDecoration b,
    double t,
  ) {
    if (identical(a, b)) return a;
    // A pill can have an unbounded radius until the painter knows its size.
    double l(double x, double y) =>
        x.isFinite && y.isFinite ? lerpDouble(x, y, t)! : (t < 0.5 ? x : y);
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return ClaySurfaceDecoration(
      color: c(a.color, b.color),
      shade: c(a.shade, b.shade),
      light: c(a.light, b.light),
      radius: l(a.radius, b.radius),
      elevation: l(a.elevation, b.elevation),
      press: l(a.press, b.press),
      lift: l(a.lift, b.lift),
      focus: l(a.focus, b.focus),
      focusColor: c(a.focusColor, b.focusColor),
      focusInset: l(a.focusInset, b.focusInset),
      lightOpacity: l(a.lightOpacity, b.lightOpacity),
      shadeOpacity: l(a.shadeOpacity, b.shadeOpacity),
      shadowOpacity: l(a.shadowOpacity, b.shadowOpacity),
      shape: _lerpShape(a, b, t),
      side: a.side == null && b.side == null
          ? null
          : BorderSide.lerp(
              a.side ?? BorderSide.none,
              b.side ?? BorderSide.none,
              t,
            ),
      shadows: a.shadows == null && b.shadows == null
          ? null
          : BoxShadow.lerpList(a.shadows, b.shadows, t),
    );
  }

  // Between two outlines; Clay's own corner of a radius is a continuous
  // corner of it on the way.
  static OutlinedBorder? _lerpShape(
    ClaySurfaceDecoration a,
    ClaySurfaceDecoration b,
    double t,
  ) {
    if (a.shape == null && b.shape == null) return null;
    // Keep the outline and its radius together when either is a pill.
    if (!a.radius.isFinite || !b.radius.isFinite) {
      return t < 0.5 ? a.shape : b.shape;
    }
    if (t == 0) return a.shape;
    if (t == 1) return b.shape;
    OutlinedBorder own(ClaySurfaceDecoration f) =>
        f.shape ?? clayCornerBorder(BorderRadius.circular(f.radius));
    final between = ShapeBorder.lerp(own(a), own(b), t);
    return between is OutlinedBorder ? between : (t < 0.5 ? a.shape : b.shape);
  }

  @override
  bool operator ==(Object other) =>
      other is ClaySurfaceDecoration &&
      other.color == color &&
      other.shade == shade &&
      other.light == light &&
      other.radius == radius &&
      other.elevation == elevation &&
      other.press == press &&
      other.lift == lift &&
      other.focus == focus &&
      other.focusColor == focusColor &&
      other.focusInset == focusInset &&
      other.lightOpacity == lightOpacity &&
      other.shadeOpacity == shadeOpacity &&
      other.shadowOpacity == shadowOpacity &&
      other.shape == shape &&
      other.side == side &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    color,
    shade,
    light,
    radius,
    elevation,
    press,
    lift,
    focus,
    focusColor,
    focusInset,
    lightOpacity,
    shadeOpacity,
    shadowOpacity,
    shape,
    side,
    shadows == null ? null : Object.hashAll(shadows!),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(ColorProperty('color', color))
      ..add(ColorProperty('shade', shade))
      ..add(DoubleProperty('radius', radius))
      ..add(DoubleProperty('elevation', elevation))
      ..add(DoubleProperty('press', press, defaultValue: 0.0))
      ..add(DoubleProperty('lift', lift, defaultValue: 0.0))
      ..add(DoubleProperty('focus', focus, defaultValue: 0.0))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(DiagnosticsProperty<BorderSide>('side', side, defaultValue: null));
  }
}

/// The corner radius of a [shape] from a style, or [fallback] for a shape
/// without one.
///
/// ```dart
/// clayRadiusOf(const StadiumBorder(), 16)
/// ```
double clayRadiusOf(OutlinedBorder? shape, double fallback) {
  BorderRadiusGeometry? corners;
  switch (shape) {
    case null:
      return fallback;
    case StadiumBorder() || CircleBorder():
      return double.infinity;
    case RoundedSuperellipseBorder(:final borderRadius):
      corners = borderRadius;
    case RoundedRectangleBorder(:final borderRadius):
      corners = borderRadius;
    case ContinuousRectangleBorder(:final borderRadius):
      // A continuous rectangle's radius bends over about twice the run.
      return borderRadius.resolve(TextDirection.ltr).topLeft.x / 2;
    default:
      return fallback;
  }
  return corners.resolve(TextDirection.ltr).topLeft.x;
}

/// The colour of something chosen that isn't the main action, such as a chip
/// that is on.
///
/// ```dart
/// clayChosenFill(ClayTheme.of(context).colors)
/// ```
Color clayChosenFill(ClayColors colors) => colors.brightness == Brightness.dark
    ? Color.lerp(
        Color.lerp(colors.clay, colors.text, 0.22)!,
        colors.accent,
        0.05,
      )!
    : Color.lerp(colors.clay, colors.accent, 0.24)!;

/// A surface, raised or pressed in, as its [decoration] says, with [child] on
/// it. For a simple recessed one, use a [ClayWell].
///
/// ```dart
/// ClaySurface(decoration: ClaySurfaceDecoration.raised(ClayTheme.of(context).colors), child: const SizedBox(width: 120, height: 48))
/// ```
class ClaySurface extends StatelessWidget {
  /// A surface with [child].
  const ClaySurface({
    super.key,
    required this.decoration,
    this.child,
    this.clipBehavior = Clip.none,
  });

  /// How it is drawn.
  final ClaySurfaceDecoration decoration;

  /// The content.
  final Widget? child;

  /// Whether [child] is clipped at the corners, such as for a picture on a
  /// card.
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.maybeOf(context);
    // How the theme cuts a corner; Clay's own is continuous.
    final corners =
        theme?.shapeScheme.corners.style ?? RawCornerStyle.continuous;
    Widget? content = child;
    if (content != null && clipBehavior != Clip.none) {
      content = ClipPath(
        clipper: _ShapeClip(
          decoration.radius,
          decoration.shape,
          Directionality.maybeOf(context),
          corners,
        ),
        clipBehavior: clipBehavior,
        child: content,
      );
    }
    // The theme's depth deepens or flattens the relief: its shadow, its
    // light and shade, and how far a press sinks. It moves in sixteenths,
    // so a theme change on its way across reuses the cached masks.
    final depth = ((theme?.shapeScheme.depth ?? 1) * 16).roundToDouble() / 16;
    final press = theme?.press ?? ClayPress.sink;
    final sinks = press == ClayPress.sink;
    // Only a sinking press moves the part down; a lift moves it up whatever.
    final travel =
        (sinks ? decoration.travel : decoration.copyWith(press: 0).travel) *
        depth;
    // Under a transform at rest too: what it holds keeps its state through a
    // press.
    if (content != null) {
      content = Transform.translate(offset: Offset(0, travel), child: content);
    }
    final direction = Directionality.maybeOf(context);
    final lit = _litFrom(
      theme?.light ?? ClayLight.topStart,
      direction ?? TextDirection.ltr,
    );
    Widget painted = _ClayPaint(
      painter: _ClayPainter(
        face: decoration,
        depth: depth,
        travel: travel,
        mirrored: lit.mirrored,
        lean: lit.lean,
        textDirection: direction,
        press: press,
        relief: theme?.relief ?? ClayRelief.standard,
        sheen: theme?.sheen ?? ClaySheen.satin,
        shadow: (theme?.shadowTint ?? ClayShadowTint.ofFill).of(
          decoration.shade,
        ),
        edge: theme?.edge ?? BorderSide.none,
        corners: corners,
        pixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 2,
      ),
      child: content,
    );
    if (press == ClayPress.squash) {
      // A squash: the part shrinks a little where it stands.
      painted = Transform.scale(
        scale: decoration.elevation > 0
            ? 1 - 0.04 * decoration.press.clamp(0.0, 1.0)
            : 1,
        child: painted,
      );
    }
    return painted;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ClaySurfaceDecoration>('decoration', decoration),
    );
  }
}

/// The paint of a surface. When the last one is gone, the kept shadows are
/// removed from memory.
class _ClayPaint extends CustomPaint {
  const _ClayPaint({required super.painter, super.child});

  @override
  RenderCustomPaint createRenderObject(BuildContext context) =>
      _RenderClayPaint(painter: painter);
}

class _RenderClayPaint extends RenderCustomPaint {
  _RenderClayPaint({super.painter});

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    claySpritesHold();
  }

  @override
  void detach() {
    claySpritesRelease();
    super.detach();
  }
}

class _ShapeClip extends CustomClipper<Path> {
  const _ShapeClip(this.radius, this.shape, this.textDirection, this.corners);

  final double radius;
  final OutlinedBorder? shape;
  final TextDirection? textDirection;
  final RawCornerStyle corners;

  @override
  Path getClip(Size size) {
    final box = Offset.zero & size;
    if (shape ?? clayStyleOutline(corners, radius, size) case final shape?) {
      return shape.getOuterPath(box, textDirection: textDirection);
    }
    final path = Path();
    clayAddShape(path, box, radius);
    return path;
  }

  @override
  bool shouldReclip(_ShapeClip old) =>
      old.radius != radius ||
      old.shape != shape ||
      old.textDirection != textDirection ||
      old.corners != corners;
}

/// The outline for corners of [radius] in [style], on a surface of [size]; null
/// for the default corners and for round ends.
///
/// ```dart
/// clayStyleOutline(RawCornerStyle.bevel, 12, const Size(120, 40))
/// ```
OutlinedBorder? clayStyleOutline(
  RawCornerStyle style,
  double radius,
  Size size,
) {
  final r = math.max(0.0, radius);
  if (style == RawCornerStyle.continuous || clayIsRound(size, r)) return null;
  return RawCornerBorder(
    style: style,
    borderRadius: BorderRadius.all(Radius.circular(r)),
  );
}

/// Clips [child] at the corners of a surface, such as the rows on a card.
///
/// ```dart
/// ClayCornerClip(radius: 20, child: Image.asset('cover.png'))
/// ```
class ClayCornerClip extends StatelessWidget {
  /// Clips [child] at corners of [radius], or at [shape].
  const ClayCornerClip({
    super.key,
    required this.radius,
    this.shape,
    required this.child,
  });

  /// The corner radius.
  final double radius;

  /// An outline from a style, in place of the [radius].
  final OutlinedBorder? shape;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final corners =
        ClayTheme.maybeOf(context)?.shapeScheme.corners.style ??
        RawCornerStyle.continuous;
    if (shape == null && corners == RawCornerStyle.continuous) {
      return RawClipRRect(
        borderRadius: BorderRadius.circular(math.max(0, radius)),
        child: child,
      );
    }
    return ClipPath(
      clipper: _ShapeClip(
        math.max(0, radius),
        shape,
        Directionality.maybeOf(context),
        corners,
      ),
      child: child,
    );
  }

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

/// The height of the darker line at the bottom of a surface, which content has
/// to stay above; 0 without one. Only a theme with a small
/// [ClayRelief.edgeSoftness] has it.
double claySeamUnder(BuildContext context, {double? depth}) {
  final theme = ClayTheme.of(context);
  final softness = theme.relief.edgeSoftness;
  if (softness == null ||
      softness >= 1 ||
      theme.relief.shade <= 0 ||
      depth == 0) {
    return 0;
  }
  final lean = _litFrom(theme.light, Directionality.of(context)).lean;
  return math.max(0, lean.dy) *
      _shadeReach *
      _mostInner *
      (theme.shapeScheme.depth ?? 1) *
      (1 - softness);
}

// The most a slab's light and shade reach in from its edge, and how much
// further a raised one's shade goes.
const double _mostInner = 8;
const double _shadeReach = 1.1;

/// How the light from [light] falls: whether it comes from the end, and which
/// way the light and the shadow at the edges move.
({bool mirrored, Offset lean}) _litFrom(
  ClayLight light,
  TextDirection direction,
) {
  final at = light.direction.resolve(direction);
  // A light straight above (or at the centre) mirrors with the text, as
  // Clay's own did; it draws the same either way.
  final mirrored = at.x > 0 || (at.x == 0 && direction == TextDirection.rtl);
  final degrees = at.x == 0 && at.y == 0
      ? 0.0
      : (math.atan2(at.x.abs(), -at.y) * 180 / math.pi).roundToDouble();
  final angle = degrees * math.pi / 180;
  final turn = math.sin(2 * angle);
  final reach = 1.4 + (math.sqrt2 - 1.4) * turn * turn;
  double snap(double v) => (v * 1e9).roundToDouble() / 1e9;
  return (
    mirrored: mirrored,
    lean: Offset(snap(math.sin(angle) * reach), snap(math.cos(angle) * reach)),
  );
}

/// How large the shadows of a surface of [size] are; a small one has smaller
/// shadows.
double _scaleFor(Size size) =>
    ((math.min(size.width, size.height) / 48).clamp(0.5, 1.5) * 4)
        .roundToDouble() /
    4;

class _ClayPainter extends CustomPainter {
  _ClayPainter({
    required this.face,
    required this.depth,
    required this.travel,
    required this.mirrored,
    required this.lean,
    required this.textDirection,
    required this.press,
    required this.relief,
    required this.sheen,
    required this.shadow,
    required this.edge,
    required this.corners,
    required this.pixelRatio,
  });

  final ClaySurfaceDecoration face;

  // The theme's relief, 1 by Clay's design.
  final double depth;

  // How far the face has moved down (a press) or up (a lift).
  final double travel;
  // The light from the end side: the masks mirror.
  final bool mirrored;

  // Which way the inner light and shade are cast, as a share of their
  // offset on each axis (from the start side).
  final Offset lean;

  final TextDirection? textDirection;
  final ClayPress press;
  final ClayRelief relief;
  final ClaySheen sheen;

  // The drop shadow's colour (the theme's shadow tint of the face's shade).
  final Color shadow;
  final BorderSide edge;

  // How the theme cuts a corner the face doesn't outline itself.
  final RawCornerStyle corners;
  final double pixelRatio;

  // A shadow at each whole level: (how far down, how soft, how strong).
  // It falls half its softness below the face, and is never softer than a
  // sixth of the face's short side: past that a small ball's shadow
  // spreads out as a square's would behind its round corners.
  static (double, double, double) _level(int level, double k, double side) {
    final (soft, strength) = switch (level) {
      0 => (2.0 * k, 0.55),
      1 => (9.0 * k, 1.0),
      _ => (16.0 * k, 1.0),
    };
    final blur = math.min(soft, math.max(2.0, side / 6));
    return (blur / 2, blur, strength);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final f = face;
    final whole = Offset.zero & size;
    final soft = relief.softness;
    // The bands inside the edges, apart from the shadow if the theme says so.
    final seam = relief.edgeSoftness ?? soft;
    final k = _scaleFor(size) * depth;
    final rect = whole.translate(0, travel);
    final radius = math.min(f.radius, math.min(size.width, size.height) / 2);
    final pressed = f.press.clamp(0.0, 1.0);
    final sinks = press == ClayPress.sink;
    // A press sinks the part into the ground: its shadow tightens and fades,
    // and is gone once it is all the way in. A squash only tightens it.
    final sunk = sinks
        ? pressed
        : (press == ClayPress.squash ? pressed * 0.5 : 0.0);
    // A sinking part's light and shade go as it sinks.
    final fade = sinks ? pressed : 0.0;
    final matte = sheen.kind == ClaySheenKind.matte;
    // An outline of the app's own; its line is drawn below, as the theme's.
    final outline = (f.shape ?? clayStyleOutline(corners, radius, size))
        ?.copyWith(side: BorderSide.none);
    if (f.shadows case final own?) {
      // The app's own shadows, along the outline, as given.
      for (final s in own) {
        final box = whole.inflate(s.spreadRadius);
        final corner = math.max(0.0, radius + s.spreadRadius);
        final round = clayPlainCorners || clayIsRound(box.size, corner);
        paintBoxShadow(
          canvas,
          RRect.fromRectAndRadius(
            box,
            Radius.circular(math.min(corner, box.shortestSide / 2)),
          ),
          s,
          shape:
              outline ??
              (round ? null : clayCornerBorder(BorderRadius.circular(corner))),
          textDirection: textDirection,
        );
      }
    } else if (f.elevation > 0 && f.shadowOpacity > 0 && sunk < 1) {
      // The shadow between its two nearest levels, cross-faded: a press
      // tightens it smoothly from two cached masks.
      // Focus swells the part: its shadow goes deeper than a hover's.
      final e =
          (f.elevation +
                  (0.2 * f.lift + 0.45 * f.focus) * (1 - sunk) -
                  1.0 * sunk)
              .clamp(0.0, 2.0);
      // ... and takes the glow's hue.
      final cast = f.focus > 0.001 && f.focusColor.a > 0
          ? Color.lerp(
              shadow,
              f.focusColor.withValues(alpha: shadow.a),
              0.4 * f.focus,
            )!
          : shadow;
      final low = math.min(e.floor(), 1);
      final t = e - low;
      for (final (level, weight) in [(low, 1 - t), (low + 1, t)]) {
        if (weight <= 0.001) continue;
        final (down, blur, strength) = _level(
          level,
          k * soft,
          math.min(size.width, size.height),
        );
        clayPaintSprite(
          canvas,
          kind: ClaySpriteKind.drop,
          rect: whole,
          radius: radius,
          blur: blur,
          offset: down,
          color: cast.withValues(
            alpha:
                cast.a *
                f.shadowOpacity *
                relief.shadow *
                strength *
                weight *
                (1 - sunk),
          ),
          pixelRatio: pixelRatio,
          shape: outline,
          textDirection: textDirection,
        );
      }
    }
    final raised = f.elevation >= 0;
    final glow = f.focus > 0.001 && f.focusColor.a > 0 ? f.focus : 0.0;
    if (raised && glow > 0) {
      // A focused part's rim catches a soft glow, lying on the ground
      // round it; none of it under the face.
      clayPaintFocusGlow(
        canvas,
        rect,
        radius,
        outline,
        f.focusColor,
        glow,
        inside: false,
        textDirection: textDirection,
      );
    }
    if (outline == null) {
      clayDrawShape(canvas, rect, radius, Paint()..color = f.color);
    } else {
      canvas.drawPath(
        outline.getOuterPath(rect, textDirection: textDirection),
        Paint()
          ..color = f.color
          ..isAntiAlias = true,
      );
    }
    // A well pressed deeper than -1 (a field in error) takes a broader
    // shade and light.
    final inner =
        (math.min(size.width, size.height) * 0.09).clamp(2.0, _mostInner) *
        depth *
        (raised ? 1.0 : (-f.elevation).clamp(1.0, 2.0));
    // A raised part's light and shade go as it sinks; the dent's come up
    // below. A matte face's light spreads wide and dim.
    final lightAlpha =
        f.lightOpacity *
        (raised ? 1 - fade : 1) *
        f.light.a *
        relief.light *
        (matte ? 0.35 : 1);
    final shadeAlpha =
        f.shadeOpacity * (raised ? 1 - fade : 1) * f.shade.a * relief.shade;
    canvas.save();
    if (outline == null) {
      clayClipShape(canvas, rect, radius);
    } else {
      canvas.clipPath(outline.getOuterPath(rect, textDirection: textDirection));
    }
    clayPaintSprite(
      canvas,
      kind: raised ? ClaySpriteKind.insetStart : ClaySpriteKind.insetEnd,
      rect: rect,
      radius: radius,
      blur: inner * 1.1 * seam * (matte ? 1.5 : 1),
      offset: inner,
      color: f.light.withValues(alpha: lightAlpha),
      pixelRatio: pixelRatio,
      mirrored: mirrored,
      lean: lean,
      shape: outline,
      textDirection: textDirection,
    );
    clayPaintSprite(
      canvas,
      kind: raised ? ClaySpriteKind.insetEnd : ClaySpriteKind.insetStart,
      rect: rect,
      radius: radius,
      blur: inner * (raised ? 1.25 : 0.9) * seam,
      offset: inner * (raised ? _shadeReach : 0.8),
      color: f.shade.withValues(alpha: shadeAlpha),
      pixelRatio: pixelRatio,
      mirrored: mirrored,
      lean: lean,
      shape: outline,
      textDirection: textDirection,
    );
    if (raised && sinks && pressed > 0.001) {
      // Pressed, the clay dents, lit as a well is: a shade comes up inside
      // its top-leading edge, where the light was, and its lower trailing
      // lip catches the light.
      // The shade is tight to its edge (offset past its blur), so none of
      // it reaches round to the lower trailing edge; the lip's light is a
      // little, in light and dark mode alike.
      clayPaintSprite(
        canvas,
        kind: ClaySpriteKind.insetStart,
        rect: rect,
        radius: radius,
        blur: inner * 0.9 * seam,
        offset: inner * 1.1,
        color: f.shade.withValues(
          alpha:
              f.shade.a *
              math.min(0.6, f.shadeOpacity * 1.6) *
              pressed *
              relief.shade,
        ),
        pixelRatio: pixelRatio,
        mirrored: mirrored,
        lean: lean,
        shape: outline,
        textDirection: textDirection,
      );
      clayPaintSprite(
        canvas,
        kind: ClaySpriteKind.insetEnd,
        rect: rect,
        radius: radius,
        blur: inner * 0.9 * seam,
        offset: inner * 0.8,
        color: f.light.withValues(
          alpha:
              f.light.a *
              math.max(0.18, f.lightOpacity * 0.2) *
              pressed *
              relief.light,
        ),
        pixelRatio: pixelRatio,
        mirrored: mirrored,
        lean: lean,
        shape: outline,
        textDirection: textDirection,
      );
    }
    if (sheen.kind == ClaySheenKind.gloss && f.elevation > 0) {
      // A glaze: a band along the lit edge, following the outline (its
      // corners, its curve), bright at the edge and falling off softly
      // inward. Its depth goes with the face's corner and height, so a key
      // takes a thin band and a card one no deeper than its corner.
      final w = rect.width, h = rect.height;
      final side = math.min(w, h);
      final depth = math.min(side * 0.3, math.max(6.0, radius * 0.9));
      final inset = math.min(2.0, side * 0.06);
      // Away from the light, in the frame the canvas draws in.
      final away = Offset(mirrored ? -lean.dx : lean.dx, lean.dy);
      final unit = away / away.distance;
      final shift = unit * depth;
      final face = rect.deflate(inset);

      // The face less the face moved away from the light, as the two
      // outlines filled even-odd: the moved one's own part lies past the
      // gradient's end and draws nothing. (Paths are not combined: Flutter's
      // web renderer fills some combined paths whole.)
      final band = ClayBandShape(
        ClayPartShape(math.max(0, radius - inset), given: outline),
        shift,
      );
      // As bright as the face's own light lets it be: a glint in light mode, a
      // faint sheen in dark mode.
      final alpha =
          (sheen.strength * f.lightOpacity * relief.light * (1 - fade)).clamp(
            0.0,
            1.0,
          ) *
          f.light.a;
      final reach =
          (unit.dx.abs() * face.width + unit.dy.abs() * face.height) / 2;
      // Drawn at the canvas's own corner, so that a page that scrolls draws the same
      // points again.
      final from = face.size.center(Offset.zero) - unit * reach;
      canvas
        ..save()
        ..translate(face.left, face.top);
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(Offset.zero & face.size, 0, 0),
        color: const Color(0xFFFFFFFF),
        sigma: Shadow.convertRadiusToSigma(math.max(0.5, depth * 0.18)),
        shape: band,
        textDirection: textDirection,
        shader: ui.Gradient.linear(
          from,
          from + shift,
          [
            f.light.withValues(alpha: alpha),
            f.light.withValues(alpha: alpha * 0.35),
            f.light.withValues(alpha: 0),
          ],
          const [0, 0.45, 1],
        ),
      );
      canvas.restore();
    }
    if (!raised && glow > 0) {
      // A focused well glows from inside its recess.
      clayPaintFocusGlow(
        canvas,
        rect,
        radius,
        outline,
        f.focusColor,
        glow,
        inside: true,
        textDirection: textDirection,
      );
    }
    canvas.restore();
    // The theme's line goes with the clay: what shows none (a row at rest, a
    // plain icon) has no line either, and as its clay comes up the line does.
    // Clay without a colour of its own still shows by its light and shade.
    final body = math
        .max(f.color.a, 4 * math.max(f.lightOpacity, f.shadeOpacity))
        .clamp(0.0, 1.0);
    final line =
        f.side ??
        (body < 1
            ? edge.copyWith(
                color: edge.color.withValues(alpha: edge.color.a * body),
              )
            : edge);
    if (line.style != BorderStyle.none && line.width > 0 && line.color.a > 0) {
      // The face's line round the clay (else the theme's), inside its edge.
      if (outline == null) {
        clayDrawShape(
          canvas,
          rect.deflate(line.width / 2),
          math.max(0, radius - line.width / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = line.width
            ..color = line.color,
        );
      } else {
        outline
            .copyWith(
              side: line.copyWith(strokeAlign: BorderSide.strokeAlignInside),
            )
            .paint(canvas, rect, textDirection: textDirection);
      }
    }
  }

  @override
  bool shouldRepaint(_ClayPainter old) =>
      old.face != face ||
      old.depth != depth ||
      old.travel != travel ||
      old.mirrored != mirrored ||
      old.lean != lean ||
      old.textDirection != textDirection ||
      old.press != press ||
      old.relief != relief ||
      old.sheen != sheen ||
      old.shadow != shadow ||
      old.edge != edge ||
      old.corners != corners ||
      old.pixelRatio != pixelRatio;
}

/// A [ClaySurface] that moves slowly to each new [decoration], such as when it
/// is pressed. With Reduce Motion it fades instead.
///
/// ```dart
/// AnimatedClaySurface(decoration: ClaySurfaceDecoration.raised(ClayTheme.of(context).colors), child: const SizedBox(width: 48, height: 48))
/// ```
class AnimatedClaySurface extends StatefulWidget {
  /// A surface with [child] or [builder].
  const AnimatedClaySurface({
    super.key,
    required this.decoration,
    this.child,
    this.foreground,
    this.builder,
    this.clipBehavior = Clip.none,
    this.stiffness,
  }) : assert(child == null || builder == null, 'child or builder, not both'),
       assert(
         (foreground == null) == (builder == null),
         'builder is given the foreground',
       );

  /// How it is drawn; a new one starts a change.
  final ClaySurfaceDecoration decoration;

  /// The content.
  final Widget? child;

  /// The colour of the text that [builder] builds.
  final Color? foreground;

  /// Builds the content in place of [child]. It gets the colour of the text,
  /// which changes together with the surface.
  final Widget Function(BuildContext context, Color foreground)? builder;

  /// Whether [child] is clipped at the corners.
  final Clip clipBehavior;

  /// The stiffness of the spring that moves it; null uses [ClayMotion.press] of
  /// the theme.
  final double? stiffness;

  @override
  State<AnimatedClaySurface> createState() => _AnimatedClaySurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ClaySurfaceDecoration>('decoration', decoration),
    );
  }
}

class _AnimatedClaySurfaceState extends State<AnimatedClaySurface>
    with SingleTickerProviderStateMixin {
  late ClaySurfaceDecoration _from = widget.decoration;
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: 1,
  );

  ClaySurfaceDecoration get _now => _t.value >= 1
      ? widget.decoration
      : ClaySurfaceDecoration.lerp(_from, widget.decoration, _t.value);

  late Color? _fromForeground = widget.foreground;

  Color? _foreground(AnimatedClaySurface to) =>
      switch ((_fromForeground, to.foreground)) {
        (final a?, final b?) => RawPalette.lerpForeground(
          a,
          b,
          _t.value,
          onA: _from.color,
          onB: to.decoration.color,
          page: ClayTheme.of(context).colors.background,
        ),
        (_, final b) => b,
      };

  @override
  void didUpdateWidget(AnimatedClaySurface old) {
    super.didUpdateWidget(old);
    if (old.decoration == widget.decoration) return;
    _fromForeground = _foreground(old);
    _from = ClaySurfaceDecoration.lerp(_from, old.decoration, _t.value);
    _t.value = 0;
    final policy = RawMotionPolicy.of(context);
    final press = ClayTheme.of(context).motion.pressSpring;
    final damping = widget.stiffness == null ? press.dampingRatio : 1.0;
    final stiffness = widget.stiffness ?? press.stiffness;
    _t.springTo(
      1,
      policy.reduceMotion
          ? policy.effects(dampingRatio: damping, stiffness: stiffness)
          : policy.spatial(dampingRatio: damping, stiffness: stiffness),
    );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) => ClaySurface(
      decoration: _now,
      clipBehavior: widget.clipBehavior,
      child: widget.builder?.call(context, _foreground(widget)!) ?? child,
    ),
  );
}

/// A recessed surface with [child] in it, such as for a chart or a number.
///
/// ```dart
/// const ClayWell(child: SizedBox(height: 48))
/// ```
class ClayWell extends StatelessWidget {
  /// A recessed surface with corners of [radius].
  const ClayWell({super.key, this.radius, this.child});

  /// The corner radius; null uses [RawCorner.medium] of the theme.
  final double? radius;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClaySurface(
    decoration: ClaySurfaceDecoration.well(
      ClayTheme.of(context).colors,
      radius: radius ?? ClayTheme.of(context).shapeScheme.corners.medium,
    ),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('radius', radius, defaultValue: null));
  }
}
