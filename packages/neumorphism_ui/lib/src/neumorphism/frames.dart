// The material: one small painter, used by name, gives every raised and pressed surface. Flutter has no inset box shadow,
// so a pressed face is an inverted copy of its own shape, blurred and clipped to it.
//
// What a surface stands on decides what it draws, so raised and pressed can't stack up: `NeumorphicSurface.resolve` is the
// whole table. A slab inside a slab is a small part, with no second big shadow. A part on a part is a plain step. A well
// inside a well is a floor, one engraved edge with no second inset. Pages use `NeumorphicSlab` and `NeumorphicWell`, which take
// no radius and no colour.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette, RawRadialGradient;

import 'helpers/geometry.dart';
import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'helpers/inner_shade.dart';
import 'helpers/kept_shades.dart';
import 'helpers/moulded.dart';
import 'helpers/pointer_depth.dart';
import 'helpers/risen_focus.dart';
import 'helpers/corners.dart';
import 'helpers/relief.dart';
import 'merge.dart';
import 'shapes.dart' show NeumorphicShapes;

/// How far a surface is raised or pressed in.
enum NeumorphicSurfaceLevel {
  /// Raised a little, such as a button, a knob or a chip.
  part,

  /// Raised as a card.
  slab,

  /// Raised the most, for one important thing. Use it only directly on the page.
  casting,

  /// Pressed in a little, such as the track of a switch or a slider.
  groove,

  /// Pressed in, such as the area round a chart or a list.
  well,
}

/// What a surface draws, once it knows on which surface it is.
enum NeumorphicDraw {
  /// Raised a little.
  part,

  /// Raised as a card.
  slab,

  /// Raised the most.
  casting,

  /// Only a light edge, for a raised surface on another raised one.
  step,

  /// Pressed in a little.
  groove,

  /// Pressed in.
  well,

  /// Only a line at the edge, for a recessed surface in another recessed one.
  floor,
}

/// Draws the widgets inside it without shadows and light. Use it in a test, to see that each state can still be
/// recognised.
///
/// ```dart
/// NeumorphicFlatScope(child: NeumorphicButton(onPressed: () {}, child: Text('Save')))
/// ```
class NeumorphicFlatScope extends InheritedWidget {
  /// A scope for [child].
  const NeumorphicFlatScope({
    super.key,
    this.flat = true,
    this.relief = 1,
    required super.child,
  });

  /// Whether the widgets inside it are flat. False gives them their relief back.
  final bool flat;

  /// How much of their relief the widgets inside it keep, from 0 to 1, for a change that animates.
  final double relief;

  /// Whether widgets at [context] are flat.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeumorphicFlatScope>()?.flat ??
      false;

  /// How much of their relief widgets at [context] keep; 1 without a scope.
  static double reliefOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<NeumorphicFlatScope>()
          ?.relief ??
      1;
  @override
  bool updateShouldNotify(NeumorphicFlatScope old) =>
      old.flat != flat || old.relief != relief;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('flat', flat, defaultValue: true))
      ..add(DoubleProperty('relief', relief, defaultValue: 1));
  }
}

Paint _facePaint(Color ground, Shader? face) {
  final paint = Paint()..isAntiAlias = true;
  if (face == null) {
    // The material has one face colour. A gradient with two identical stops
    // adds a shader and its GPU program work without changing that colour.
    paint.color = ground;
  } else {
    paint.shader = face;
  }
  return paint;
}

/// The gradient of a surface for the form of [elevation]; without a form it is [face].
Shader? _formed(
  Rect box,
  NeumorphicColors c,
  NeumorphicReliefDepth elevation,
  Shader? face,
  Color? base,
) {
  final form = elevation.form;
  if (form == null || (face != null && base == null)) return face;
  return neumorphicFormSurface(box, c, form, base);
}

/// The gradient of a surface in [form], from [base] or else the background colour; null for one flat colour.
Shader? neumorphicFormSurface(
  Rect box,
  NeumorphicColors c,
  NeumorphicForm form, [
  Color? base,
]) {
  final hi = base == null ? c.surfaceStart : _shade(base, .08);
  final lo = base == null ? c.surfaceEnd : _shade(base, -.1);
  return switch (form) {
    NeumorphicForm.flat =>
      base == null ? null : neumorphicLinearGradient(box, 0, [base, base]),
    NeumorphicForm.convex => neumorphicLinearGradient(box, c.litAngle(145), [
      hi,
      lo,
    ]),
    NeumorphicForm.concave => neumorphicLinearGradient(box, c.litAngle(145), [
      lo,
      hi,
    ]),
    NeumorphicForm.dome => RawRadialGradient(
      center: Alignment(c.litAcross(.32) * 2 - 1, c.litDown(.32) * 2 - 1),
      radius: .95,
      colors: base == null
          ? [c.domeLight, c.domeMid, c.domeDark]
          : [hi, base, lo],
    ).createShader(box),
  };
}

Color _shade(Color base, double by) {
  final hsl = HSLColor.fromColor(base);
  return hsl
      .withLightness((hsl.lightness + by).clamp(0.0, 1.0))
      .toColor()
      .withValues(alpha: base.a);
}

/// The [shape], larger by [spread] on each side.
Path _spread(Path shape, Rect box, double spread) {
  if (spread == 0 || box.isEmpty) return shape;
  final sx = (box.width + 2 * spread) / box.width;
  final sy = (box.height + 2 * spread) / box.height;
  final c = box.center;
  return shape.transform(
    Float64List.fromList([
      sx, 0, 0, 0, //
      0, sy, 0, 0, //
      0, 0, 1, 0, //
      c.dx - sx * c.dx, c.dy - sy * c.dy, 0, 1,
    ]),
  );
}

/// The offset and the blur of a shadow, for light from the top left.
typedef NeumorphicThrow = (Offset, double);

/// Draws [shape] as a raised surface.
void neumorphicPaintRaised(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  required NeumorphicThrow light,
  required NeumorphicThrow dark,
  Color? lightColor,
  Color? darkColor,
  Shader? surface,
  Color? base,
  double surfaceAngle = 145,
  bool flat = false,
  bool innerHighlight = false,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
  NeumorphicKeptShades? kept,
}) {
  final box = shape.getBounds();
  final given = elevation.shadows;
  if (!flat && given != null) {
    for (final s in given) {
      if (s.spreadRadius == 0 && s.blurStyle == BlurStyle.normal) {
        neumorphicPaintSoft(
          canvas,
          shape,
          s.offset,
          s.color,
          blur: s.blurSigma,
        );
        continue;
      }
      canvas.drawPath(
        _spread(shape, box, s.spreadRadius).shift(s.offset),
        s.toPaint(),
      );
    }
  } else if (!flat && elevation.depth > 0) {
    Color strength(Color color) =>
        color.withValues(alpha: math.min(1.0, color.a * elevation.strength));
    // In dark mode the light side stays close to the surface, a innerHighlight and not a halo: it never reaches further
    // than the dark side's own offset.
    final lit = c.dark && lightColor == null
        ? (light.$1 * .4, light.$2 * .45)
        : light;
    neumorphicPaintSoft(
      canvas,
      shape,
      c.lit(dark.$1) * elevation.depth,
      strength(darkColor ?? c.shadow),
      blur: dark.$2 * elevation.depth * elevation.blur / 2,
      kept: kept,
    );
    neumorphicPaintSoft(
      canvas,
      shape,
      c.lit(lit.$1) * elevation.depth,
      strength(lightColor ?? c.highlight),
      blur: lit.$2 * elevation.depth * elevation.blur / 2,
      kept: kept,
    );
  }
  canvas.drawPath(
    shape,
    _facePaint(c.background, _formed(box, c, elevation, surface, base)),
  );
  if (!flat && innerHighlight) _paintEdges(canvas, shape, box, c);
  if (!flat) _paintOutline(canvas, shape, c, elevation, base);
}

/// Draws a thin line round a surface with little relief, unless it has a colour of its own, [own].
void _paintOutline(
  Canvas canvas,
  Path shape,
  NeumorphicColors c,
  NeumorphicReliefDepth elevation,
  Color? own,
) {
  if (elevation.outline <= 0 || neumorphicIsColourSurface(own, c)) return;
  // A pixel wide, all of it inside the edge: half of one on each side of it would be half as dark.
  canvas
    ..save()
    ..clipPath(shape)
    ..drawPath(
      shape,
      neumorphicStrokePaint(
        c.quiet.withValues(alpha: c.quiet.a * elevation.outline),
        2,
      ),
    )
    ..restore();
}

void _paintEdges(
  Canvas canvas,
  Path shape,
  Rect box,
  NeumorphicColors c, [
  double opacity = 1,
]) {
  canvas.save();
  canvas.clipPath(shape);
  canvas.drawPath(
    _outside(shape, box, c.lit(const Offset(1, 1)), 4),
    neumorphicFillPaint(
      c.innerHighlight.withValues(alpha: c.innerHighlight.a * opacity),
    ),
  );
  canvas.drawPath(
    _outside(shape, box, c.lit(const Offset(-1, -1)), 4),
    neumorphicFillPaint(c.crease.withValues(alpha: c.crease.a * opacity)),
  );
  canvas.restore();
}

Path _outside(Path shape, Rect box, Offset by, double pad) => Path()
  ..fillType = PathFillType.evenOdd
  ..addRect(box.inflate(pad))
  ..addPath(shape, by);

/// Draws [shape] as a recessed surface.
void neumorphicPaintPressed(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  required NeumorphicThrow light,
  required NeumorphicThrow dark,
  Color? lightColor,
  Color? darkColor,
  Color? tone,
  Shader? surface,
  Color? base,
  double surfaceAngle = 145,
  bool flat = false,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
  NeumorphicKeptShades? kept,
}) {
  final box = shape.getBounds();
  canvas.drawPath(
    shape,
    _facePaint(c.background, _formed(box, c, elevation, surface, base)),
  );
  if (flat) return;
  final given = elevation.shadows;
  if (given != null) {
    // An app's own shadows, inside the pressed surface.
    canvas.save();
    canvas.clipPath(shape);
    for (final s in given) {
      final pad = s.blurRadius + s.offset.distance + s.spreadRadius.abs() + 2;
      canvas.drawPath(
        _outside(_spread(shape, box, -s.spreadRadius), box, s.offset, pad),
        s.toPaint(),
      );
    }
    canvas.restore();
    return;
  }
  if (elevation.depth == 0) {
    _paintOutline(canvas, shape, c, elevation, tone ?? base);
    return;
  }
  Color strength(Color color) =>
      color.withValues(alpha: math.min(1.0, color.a * elevation.strength));
  // A coloured surface keeps its colour: its light and shade inside are its own lighter and darker tones, never the
  // ground's white wash over it.
  if (tone != null) {
    final (hi, lo) = neumorphicTones(tone, c);
    lightColor = hi;
    darkColor = lo.withValues(alpha: math.max(lo.a, darkColor?.a ?? 0));
  }
  canvas.save();
  canvas.clipPath(shape);
  final pad =
      (light.$2 * elevation.blur +
              dark.$2 * elevation.blur +
              light.$1.distance +
              dark.$1.distance) *
          elevation.depth +
      2;
  neumorphicPaintInside(
    canvas,
    shape,
    c.lit(light.$1) * elevation.depth,
    strength(lightColor ?? c.highlight),
    blur: light.$2 * elevation.depth * elevation.blur / 2,
    pad: pad,
    kept: kept,
  );
  neumorphicPaintInside(
    canvas,
    shape,
    c.lit(dark.$1) * elevation.depth,
    strength(darkColor ?? c.shadowInset),
    blur: dark.$2 * elevation.depth * elevation.blur / 2,
    pad: pad,
    kept: kept,
  );
  canvas.restore();
  _paintOutline(canvas, shape, c, elevation, tone ?? base);
}

/// A lighter and a darker tone of [surface], for the light and the shadow in it.
(Color, Color) neumorphicTones(Color surface, NeumorphicColors c) {
  final opaque = surface.withValues(alpha: 1);
  if (opaque == c.pigment.withValues(alpha: 1)) {
    return (
      c.pigmentHi.withValues(alpha: .55),
      c.pigmentDk.withValues(alpha: .75),
    );
  }
  final hsl = HSLColor.fromColor(opaque);
  return (
    hsl
        .withLightness((hsl.lightness + .12).clamp(0.0, 1.0))
        .toColor()
        .withValues(alpha: .55),
    hsl
        .withLightness((hsl.lightness - .2).clamp(0.0, 1.0))
        .toColor()
        .withValues(alpha: .75),
  );
}

/// Whether [fill] is a colour of its own, and not the background or a tint of it.
bool neumorphicIsColourSurface(Color? fill, NeumorphicColors c) {
  if (fill == null || fill.a < .5) return false;
  final g = c.background;
  final d = (fill.r - g.r).abs() + (fill.g - g.g).abs() + (fill.b - g.b).abs();
  return d > .3 && HSLColor.fromColor(fill).saturation > .2;
}

/// The colour of text and icons on [fill], unless a style sets one. On another colour than the accent and the
/// background, it is the one that can be read better.
Color neumorphicForegroundOn(Color? fill, NeumorphicColors c) {
  if (fill == null) return c.onPigment;
  final face = fill.a == 1 ? fill : Color.alphaBlend(fill, c.background);
  if (face == c.pigment) return c.onPigment;
  if (face == c.background) return c.text;
  return RawPalette.mostReadable([c.onPigment, c.text], on: [face]);
}

/// Draws [shape] raised or pressed in, as [draw] says.
void neumorphicPaintCast(
  Canvas canvas,
  Path shape,
  NeumorphicDraw draw,
  NeumorphicColors c, {
  bool flat = false,
  Shader? surface,
  Color? base,
  Color? tone,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  switch (draw) {
    case NeumorphicDraw.part:
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        light: (const Offset(-4, -4), 10),
        dark: (const Offset(5, 5), 12),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.slab:
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        // The brighter dark-mode highlight belongs near the surface. A wide
        // throw can wash over a caption sitting above a card on the wall.
        light: c.dark
            ? (const Offset(-5, -5), 12)
            : (const Offset(-10, -10), 24),
        dark: (const Offset(12, 12), 28),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.casting:
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        light: (const Offset(-16, -16), 36),
        dark: (const Offset(20, 20), 44),
        darkColor: c.shadowDeep,
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.step:
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        light: (const Offset(-1, -1), 3),
        dark: (const Offset(1, 1), 3),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.groove:
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        tone: tone,
        light: (const Offset(-3, -3), 7),
        dark: (const Offset(3, 3), 7),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.well:
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        tone: tone,
        light: (const Offset(-6, -6), 14),
        dark: (const Offset(6, 6), 14),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.floor:
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        tone: tone,
        light: (const Offset(-1, -1), 3),
        dark: (const Offset(1, 1), 3),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
  }
}

/// Draws the keyboard focus of a raised surface: it is raised further. [amount] is from 0 to 1, and [reach] makes the
/// shadows smaller for a small surface.
///
/// [NeumorphicReliefDepth.focusLift] of [elevation] scales it; 0 draws nothing.
void neumorphicPaintFocusLift(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  double amount = 1,
  double reach = 1,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  final lift = elevation.focusLift;
  if (amount <= 0 || lift <= 0) return;
  // Focus shows on a look with its relief turned low too: by default the lift keeps a least throw of its own (.75 of
  // the depth, a near pair of 5.5), which the relief's focusLift scales as it scales the rest.
  final depth = math.max(elevation.depth, .75) * lift;
  final least = 5.5 * lift;
  final d = depth * reach;
  final box = shape.getBounds();
  final shade = c.shadowDeep;
  final white = const Color(0xFFFFFFFF);
  // The lit side: light mode's white, and in dark mode the wall lit toward its ink, without the pigment's hue.
  final lit = c.dark ? Color.lerp(c.background, c.text, .7)! : white;
  // A small part (a checkbox's box) rises a little less, so its lit copy never reads as a second box beside it.
  final near = (math.min(box.width, box.height) * .22)
      .clamp(least, math.max(least, 9 * depth * math.sqrt(reach)))
      .toDouble();
  // In dark mode the light round a long part (a stepper's groove, a wide button) stays close to its edge, with only a
  // breath of the wide light: a wide soft light read as a glow beside its keys, and a light thrown further as a second
  // pill above it. It is blurred as every relief light is, so it falls off over several pixels: never a hard copy of
  // the outline, with a notch where that copy ends. A round or small part keeps its longer throw, which a clear focus needs,
  // and so does a slim one (a chip).
  final large =
      c.dark &&
      near * .9 > 6 * lift &&
      box.shortestSide >= 40 &&
      box.longestSide >= 1.5 * box.shortestSide;
  final rim = large ? 5 * lift : near * .9;
  neumorphicPaintAround(canvas, shape, [
    // The wide pair.
    (
      c.lit(const Offset(9, 9)) * d,
      shade.withValues(alpha: math.min(1, shade.a * 1.5) * amount),
      9 * d,
    ),
    (
      c.lit(const Offset(-7, -7)) * d,
      lit.withValues(alpha: (large ? .12 : (c.dark ? .28 : 1)) * amount),
      8 * d,
    ),
    // The near pair, crisp under the edge.
    (
      c.lit(Offset(near, near)),
      shade.withValues(alpha: math.min(1, shade.a * 2.1) * amount),
      near * .275,
    ),
    (
      c.lit(Offset(-rim, -rim)),
      lit.withValues(alpha: (c.dark ? .95 : 1) * amount),
      near * .275,
    ),
  ]);
}

/// How much lighter the edge of a checkbox or a radio button is in dark mode, so that it can be seen.
const double _darkSocketLip = 2.4;

/// The light edge of a recessed surface with the focus, in dark mode; null in light mode.
Color? _deeperLip(NeumorphicColors c, double focus) => c.dark && focus > 0
    ? Color.lerp(c.background, c.highlight, 1 + focus)
    : null;

/// Draws the keyboard focus of a recessed surface, such as the track of a switch: it is pressed in further. With
/// [alone] nothing else shows the focus, so in dark mode its edge is lighter too.
void neumorphicPaintHollowFocus(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  double amount = 1,
  bool alone = false,
}) {
  if (amount <= 0) return;
  final box = shape.getBounds();
  final reach = (box.shortestSide * .25).clamp(2.0, 4.0).toDouble();
  final shade = c.shadowInset;
  canvas.save();
  canvas.clipPath(shape);
  if (alone && c.dark) {
    neumorphicPaintInside(
      canvas,
      shape,
      c.lit(Offset(-reach, -reach)),
      Color.lerp(
        c.background,
        c.highlight,
        _darkSocketLip + 2.6,
      )!.withValues(alpha: amount),
      blur: reach * 2.5 / 2,
      pad: reach * 3 + 2,
    );
  }
  neumorphicPaintInside(
    canvas,
    shape,
    c.lit(Offset(reach, reach)),
    shade.withValues(alpha: shade.a * .7 * amount),
    blur: reach * 2.5 / 2,
    pad: reach * 3 + 2,
  );
  canvas.restore();
}

// A pigmented hollow (a checked box) deepened for focus by [f]: the wall's side in the shade in a deep tone of its own
// [pigment], the far side catching the light in a pale one, so it reads as pressed further in, as an empty box does, and
// stays one clean colour.
void _paintPigmentDeeper(
  Canvas canvas,
  Path shape,
  NeumorphicColors c,
  Color pigment,
  double f,
) {
  final reach = shape.getBounds().shortestSide * .2;
  final hsl = HSLColor.fromColor(pigment.withValues(alpha: 1));
  Color tone(double lightness) =>
      hsl.withLightness(lightness.clamp(0.0, 1.0)).toColor();
  canvas.save();
  canvas.clipPath(shape);
  for (final (way, color) in [
    (-1.0, tone(hsl.lightness + (1 - hsl.lightness) * .45)),
    (1.0, tone(hsl.lightness * .55)),
  ]) {
    neumorphicPaintInside(
      canvas,
      shape,
      c.lit(Offset(reach, reach)) * way,
      color.withValues(alpha: .9 * f),
      blur: reach * .9,
      pad: reach * 3 + 2,
    );
  }
  canvas.restore();
}

/// Animates the focus, the depth and the tint of a surface.
class _FaceTween extends Tween<(double, double, double, double)> {
  _FaceTween({super.end});

  @override
  (double, double, double, double) lerp(double t) {
    final a = begin ?? end!, b = end!;
    return (
      a.$1 + (b.$1 - a.$1) * t,
      a.$2 + (b.$2 - a.$2) * t,
      a.$3 + (b.$3 - a.$3) * t,
      a.$4 + (b.$4 - a.$4) * t,
    );
  }
}

class _CastPainter extends CustomPainter {
  _CastPainter(
    this.draw,
    this.radius,
    this.round,
    this.c,
    this.flat,
    this.live,
    this.outlined,
    this.depression,
    this.pressedDraw, {
    this.boundary = false,
    this.border,
    this.fill,
    this.side,
    this.elevation = const NeumorphicReliefDepth(),
    this.focus = 0,
    this.keyed = 0,
    this.extendBelow = 0,
  });
  final NeumorphicDraw draw;
  final double radius;
  final bool round, flat, outlined, boundary;

  /// How much of the accent's tint it has, from 0 to 1.
  final double live;
  final NeumorphicColors c;
  final double depression;
  final NeumorphicDraw pressedDraw;
  final OutlinedBorder? border;
  final Color? fill;
  final BorderSide? side;
  final NeumorphicReliefDepth elevation;

  /// How far the focus or a mouse presses it in further, from 0 to 1.
  final double focus;

  /// How much of that is from the keyboard focus, from 0 to 1.
  final double keyed;

  /// How far it draws on below its box.
  final double extendBelow;
  @override
  void paint(Canvas canvas, Size size) {
    size = Size(size.width, size.height + extendBelow);
    final box = Offset.zero & size;
    final shape =
        border?.neumorphicPath(box) ??
        neumorphicRound(
          RRect.fromRectAndRadius(
            box,
            Radius.circular(round ? size.shortestSide / 2 : radius),
          ),
        );
    // A colour face (the pigment on a checked box, a filled key) keeps its colour when it sinks.
    final tone = neumorphicIsColourSurface(fill, c) ? fill : null;
    final face = fill == null
        ? null
        : neumorphicLinearGradient(box, 145, [fill!, fill!]);
    if (depression == 0 && boundary && draw == NeumorphicDraw.groove) {
      // A control found by its edge, with no line to find it by: a tighter, darker inset, so the well's rim reads
      // as an edge at a glance, light and dark mode.
      // Focus deepens it: a longer, softer, darker inset (it stays a hollow, never raised: a raised field read as a
      // slab), and the caret does the rest.
      // In dark mode the wall's light and shade both sit close to the dark wall: the socket's lip lifts further and its
      // shade goes deeper than in light mode, so its edge (and each state's change of it) reads as light mode's does.
      final f = focus;
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        light: (Offset(-3 - 2 * f, -3 - 2 * f), 5 + 5 * f),
        lightColor: c.dark
            ? Color.lerp(c.background, c.highlight, _darkSocketLip + 2.6 * f)
            : _deeperLip(c, f),
        dark: (Offset(3 + 3 * f, 3 + 3 * f), 5 + 7 * f),
        darkColor: c.shadowInset.withValues(
          alpha: math.min(
            1,
            c.shadowInset.a *
                ((c.dark ? 1.7 : 1.35) + (c.dark ? 1.3 : .75) * f),
          ),
        ),
        surface: face,
        base: fill,
        tone: tone,
        flat: flat,
        elevation: elevation,
      );
      // The wall's shade is lost on the pigment of a checked box: its deepening is said in the pigment's own tones.
      // A coloured field has room for that shade, and words on it.
      if (tone != null && keyed > 0 && size.shortestSide < 32) {
        _paintPigmentDeeper(canvas, shape, c, tone, keyed);
      }
    } else if (depression == 0 &&
        focus > 0 &&
        (draw == NeumorphicDraw.groove || draw == NeumorphicDraw.well)) {
      // A focused groove or well goes deeper, by [focus]: a longer, softer, darker inset. It stays a hollow: focus
      // never raises an inset part, which would turn the field into a slab.
      final (o, b) = draw == NeumorphicDraw.groove ? (3.0, 7.0) : (6.0, 14.0);
      final f = focus;
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        light: (Offset(-o - 2 * f, -o - 2 * f), b + 5 * f),
        lightColor: _deeperLip(c, f),
        dark: (Offset(o + 3 * f, o + 3 * f), b + 7 * f),
        darkColor: c.shadowInset.withValues(
          alpha: math.min(1, c.shadowInset.a * (1 + .7 * f)),
        ),
        surface: face,
        base: fill,
        tone: tone,
        flat: flat,
        elevation: elevation,
      );
    } else if (depression == 0) {
      neumorphicPaintCast(
        canvas,
        shape,
        draw,
        c,
        flat: flat,
        surface: face,
        base: fill,
        tone: tone,
        elevation: elevation,
      );
    } else if (depression == 1) {
      neumorphicPaintCast(
        canvas,
        shape,
        pressedDraw,
        c,
        flat: flat,
        surface: face,
        base: fill,
        tone: tone,
        elevation: elevation,
      );
    } else {
      // One depth from raised through flat to pressed: the raised pair shrinks to nothing by the middle, where the
      // face lies flush with the wall, and the pressed pair grows from nothing after it. A release runs back the same
      // way from wherever it is.
      final up = math.max(0.0, 1 - 2 * depression);
      final down = math.max(0.0, 2 * depression - 1);
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        light: (const Offset(-4, -4), 10),
        dark: (const Offset(5, 5), 12),
        surface: face,
        base: fill,
        elevation: elevation.copyWith(
          depth: elevation.depth * up,
          strength: elevation.strength * up,
        ),
        flat: flat || draw == NeumorphicDraw.step || up == 0,
        innerHighlight: false,
      );
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        light: (const Offset(-3, -3), 7),
        dark: (const Offset(3, 3), 7),
        surface: face,
        base: fill,
        tone: tone,
        elevation: elevation.copyWith(
          depth: elevation.depth * down,
          strength: elevation.strength * down,
        ),
        flat: flat || pressedDraw == NeumorphicDraw.floor || down == 0,
      );
    }
    if (live > 0) {
      // Selected or on: one even tint of the pigment over the whole pressed face, never a band.
      canvas.drawPath(
        shape,
        Paint()
          ..isAntiAlias = true
          ..color = c.wash.withValues(alpha: c.wash.a * live),
      );
    }
    if (outlined || side != null) {
      final edge = side ?? BorderSide(color: c.edge, width: 1.5);
      if (border != null) {
        border!.copyWith(side: edge).paint(canvas, box);
      } else if (edge.style != BorderStyle.none) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            box.deflate(edge.width / 2),
            Radius.circular(
              ((round ? size.shortestSide / 2 : radius) - edge.width / 2).clamp(
                0,
                double.infinity,
              ),
            ),
          ),
          neumorphicStrokePaint(edge.color, edge.width),
        );
      }
    } else if (flat && boundary) {
      // A control found by its edge, lying flat, has no relief left to be found by: its outline is printed in the quiet
      // ink, as a flat switch's track and a flat dial's collar are, so a radio or box is still there beside its words.
      canvas.drawPath(shape, neumorphicStrokePaint(c.quiet, 1));
    }
  }

  @override
  bool shouldRepaint(_CastPainter o) =>
      o.draw != draw ||
      o.radius != radius ||
      o.round != round ||
      o.c != c ||
      o.flat != flat ||
      o.live != live ||
      o.outlined != outlined ||
      o.boundary != boundary ||
      o.depression != depression ||
      o.focus != focus ||
      o.keyed != keyed ||
      o.pressedDraw != pressedDraw ||
      o.border != border ||
      o.fill != fill ||
      o.side != side ||
      o.elevation != elevation ||
      o.extendBelow != extendBelow;
}

/// Tells the widgets in [child] that they are on a surface like [on], without drawing one.
class NeumorphicSeat extends StatelessWidget {
  /// Puts [child] on a surface like [on].
  const NeumorphicSeat({super.key, required this.on, required this.child});

  /// The surface that they are on.
  final NeumorphicDraw on;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      NeumorphicHolder(drawn: on, child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<NeumorphicDraw>('on', on));
  }
}

/// Tells the widgets inside a surface whether it is raised or pressed in, its [shape], its [padding] and the width of
/// its outline. Neumorphism's own surfaces have one. Put one round the content of a surface of your own, so that
/// components inside it fit in. [maybeOf] finds the nearest one.
///
/// ```dart
/// Builder(
///   builder: (context) {
///     final holder = NeumorphicHolder.maybeOf(context);
///     return Text(holder?.sunken ?? false ? 'In a well' : 'Not in a well');
///   },
/// )
/// ```
class NeumorphicHolder extends InheritedWidget {
  /// A surface that draws [drawn], with [child] inside.
  ///
  /// ```dart
  /// NeumorphicHolder(
  ///   drawn: NeumorphicDraw.well,
  ///   shape: NeumorphicTheme.of(context).shapes.corner(18),
  ///   padding: const EdgeInsets.all(14),
  ///   child: NeumorphicWell(child: Text('The floor of a well')),
  /// )
  /// ```
  const NeumorphicHolder({
    super.key,
    required this.drawn,
    this.shape,
    this.padding = EdgeInsets.zero,
    this.rim = 0,
    required super.child,
  }) : assert(rim >= 0);

  /// What the surface draws: raised, pressed in, or level with the surface round it.
  final NeumorphicDraw drawn;

  /// The outline of the surface; null if it has none.
  final OutlinedBorder? shape;

  /// The space between the outline and the content.
  final EdgeInsets padding;

  /// The width of the outline's line; 0 if it has none.
  final double rim;

  /// Whether it is raised.
  bool get raised => switch (drawn) {
    NeumorphicDraw.part ||
    NeumorphicDraw.slab ||
    NeumorphicDraw.casting => true,
    _ => false,
  };

  /// Whether it is pressed in.
  bool get sunken =>
      drawn == NeumorphicDraw.groove || drawn == NeumorphicDraw.well;

  /// Whether it is level with the surface round it.
  bool get flush =>
      drawn == NeumorphicDraw.step || drawn == NeumorphicDraw.floor;

  /// The nearest surface round [context], or null on the page.
  static NeumorphicHolder? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeumorphicHolder>();

  @override
  bool updateShouldNotify(NeumorphicHolder oldWidget) =>
      oldWidget.drawn != drawn ||
      oldWidget.shape != shape ||
      oldWidget.padding != padding ||
      oldWidget.rim != rim;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<NeumorphicDraw>('drawn', drawn))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DoubleProperty('rim', rim, defaultValue: 0));
  }
}

/// The outline, the padding and the width of the line of the nearest surface; null on the page. Not exported.
({OutlinedBorder border, EdgeInsets padding, double rim})? neumorphicHolder(
  BuildContext context,
) {
  final holder = NeumorphicHolder.maybeOf(context);
  final border = holder?.shape;
  return border == null
      ? null
      : (border: border, padding: holder!.padding, rim: holder.rim);
}

/// The surface that one of [cast] at [context] merges with; null if it is drawn as on the page. Not exported.
NeumorphicDraw? neumorphicStandingOn(
  BuildContext context,
  NeumorphicSurfaceLevel cast, {
  NeumorphicMerge? merge,
}) =>
    NeumorphicMerge.resolve(context, own: merge, level: cast) ==
        NeumorphicMerge.separate
    ? null
    : NeumorphicSurface.on(context);

/// A surface, raised or pressed in. A [NeumorphicSlab] and a [NeumorphicWell] are simpler.
///
/// ```dart
/// NeumorphicSurface(cast: NeumorphicSurfaceLevel.part, padding: EdgeInsets.all(16), child: Text('Raised content'))
/// ```
class NeumorphicSurface extends StatelessWidget {
  /// A surface round [child].
  const NeumorphicSurface({
    super.key,
    required this.cast,
    this.radius,
    this.round = false,
    this.padding = EdgeInsets.zero,
    this.live = false,
    this.outlined = false,
    this.boundary = false,
    this.depression = 0,
    this.style,
    this.themeStyle,
    this.shape,
    this.states = const {},
    this.merge,
    this.extendBelow = 0,
    this.child,
  }) : assert((radius ?? 0) >= 0),
       assert(extendBelow >= 0),
       assert(depression >= 0 && depression <= 1);

  /// How far it is raised or pressed in. On another surface it can be less.
  final NeumorphicSurfaceLevel cast;

  /// The corner radius, if there is no shape.
  final double? radius;

  /// Whether it is a circle, if there is no shape.
  final bool round;

  /// The space round [child].
  final EdgeInsetsGeometry padding;

  /// Whether it has a tint of the accent colour, as something that is on.
  final bool live;

  /// Whether it has an outline in high contrast.
  final bool outlined;

  /// Whether its edge has to be clear, as for a checkbox or a field. Its shadow is then stronger.
  final bool boundary;

  /// How far a raised surface is pressed in, from 0 to 1.
  final double depression;

  /// The style, used before [themeStyle].
  final NeumorphicStyle? style;

  /// The style from the theme.
  final NeumorphicStyle? themeStyle;

  /// The shape, if no style sets one.
  final OutlinedBorder? shape;

  /// The states to show.
  final Set<WidgetState> states;

  /// How it is drawn on another surface: as one piece with it, or as on the page. Null uses the nearest
  /// [NeumorphicMergeScope], then [NeumorphicThemeData.merges].
  final NeumorphicMerge? merge;

  /// How far it is drawn on below its box. A panel at the bottom of the screen
  /// runs off it, and shows no edge there. Defaults to 0.
  final double extendBelow;

  /// The content placed inside this component.
  final Widget? child;

  /// What [cast] draws on [on], or on the page if that is null.
  static NeumorphicDraw resolve(
    NeumorphicSurfaceLevel cast,
    NeumorphicDraw? on,
  ) {
    switch (cast) {
      case NeumorphicSurfaceLevel.groove:
        return on == NeumorphicDraw.groove || on == NeumorphicDraw.floor
            ? NeumorphicDraw.floor
            : NeumorphicDraw.groove;
      case NeumorphicSurfaceLevel.well:
        return switch (on) {
          NeumorphicDraw.well ||
          NeumorphicDraw.groove ||
          NeumorphicDraw.floor => NeumorphicDraw.floor,
          NeumorphicDraw.part || NeumorphicDraw.step => NeumorphicDraw.groove,
          _ => NeumorphicDraw.well,
        };
      case NeumorphicSurfaceLevel.part:
        return on == NeumorphicDraw.part || on == NeumorphicDraw.step
            ? NeumorphicDraw.step
            : NeumorphicDraw.part;
      case NeumorphicSurfaceLevel.slab:
        return switch (on) {
          null => NeumorphicDraw.slab,
          NeumorphicDraw.part || NeumorphicDraw.step => NeumorphicDraw.step,
          _ => NeumorphicDraw.part,
        };
      case NeumorphicSurfaceLevel.casting:
        return switch (on) {
          null => NeumorphicDraw.casting,
          NeumorphicDraw.part || NeumorphicDraw.step => NeumorphicDraw.step,
          _ => NeumorphicDraw.part,
        };
    }
  }

  static double _defaultRadius(
    NeumorphicShapes s,
    NeumorphicSurfaceLevel cast,
  ) => switch (cast) {
    NeumorphicSurfaceLevel.slab || NeumorphicSurfaceLevel.casting => s.slab,
    NeumorphicSurfaceLevel.well => s.well,
    NeumorphicSurfaceLevel.part || NeumorphicSurfaceLevel.groove => s.control,
  };

  /// The surface round [context]; null on the page.
  static NeumorphicDraw? on(BuildContext context) =>
      NeumorphicHolder.maybeOf(context)?.drawn;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    final c = theme.colors;
    // What it stands on, as its choice has it: a surface that stands separate draws as on the wall.
    final standing = neumorphicStandingOn(context, cast, merge: merge);
    final draw = resolve(cast, standing);
    // An app's plain outline keeps its width and shape in error, in the look's failure ink.
    final look = neumorphicStateColors(
      neumorphicStyleOf(
        [style, themeStyle],
        {...NeumorphicStatesScope.of(context), ...states},
      ),
      c,
    );
    final ownPadding =
        look.padding(Directionality.of(context)) ??
        padding.resolve(Directionality.of(context));
    final customShape = look.shape ?? shape;
    final familyShape = round
        ? theme.shapes.circle()
        : theme.shapes.corner(radius ?? _defaultRadius(theme.shapes, cast));
    final edge =
        look.side ??
        (outlined && theme.highContrast || look.sideColor != null
            ? BorderSide(
                color: look.sideColor ?? c.edge,
                width: neumorphicEdgeWidth,
              )
            : null);
    return AnimatedNeumorphicShape(
      shape: neumorphicCut(context, look, shape ?? familyShape),
      builder: (context, border) {
        final safePadding =
            ownPadding +
            (customShape?.dimensions.resolve(Directionality.of(context)) ??
                EdgeInsets.zero);
        Widget content = Padding(padding: safePadding, child: child);
        final words = look.textStyle;
        final foreground = look.foregroundColor;
        if (words != null || foreground != null) {
          content = DefaultTextStyle.merge(
            style: (words ?? const TextStyle()).copyWith(color: foreground),
            child: content,
          );
        }
        if (foreground != null || look.iconSize != null) {
          content = IconTheme.merge(
            data: IconThemeData(color: foreground, size: look.iconSize),
            child: content,
          );
        }
        content = neumorphicSized(look, content);
        // A groove or a well with focus (a field being typed in, a code's cell, the wheel) deepens; the caret, or the
        // lens, does the rest. Eased, and always in the tree. Inside a part that rises for focus (a row's icon well, a
        // card's picture window) it keeps its depth: the rise says where focus is.
        final focused =
            (draw == NeumorphicDraw.groove || draw == NeumorphicDraw.well) &&
            (states.contains(WidgetState.focused) ||
                NeumorphicStatesScope.of(context)
                    .contains(WidgetState.focused)) &&
            !NeumorphicRisenFocus.of(context);
        // A socket that is itself the control (a box, a radio, a field's well: found by its edge) answers the pointer
        // in the same depth: part of the way down under it, and all the way while it is held. Inside a part that
        // swells or rises it keeps its depth, as above.
        final socket =
            boundary &&
            draw == NeumorphicDraw.groove &&
            !states.contains(WidgetState.disabled) &&
            !NeumorphicSwellingFace.of(context) &&
            !NeumorphicRisenFocus.of(context);
        final held = socket && states.contains(WidgetState.pressed);
        final under = socket && states.contains(WidgetState.hovered);
        final motion = NeumorphicMotion.of(context);
        // A flat scope's relief share eases the light and shadow rather than dropping them at once.
        final relief = NeumorphicFlatScope.reliefOf(context);
        final own = neumorphicElevation(theme, look);
        final elevation = relief >= 1
            ? own
            : own.copyWith(
                depth: own.depth * relief,
                strength: own.strength * relief,
              );
        // A part chosen or let go (raised to pressed in, and back) moves through one depth, flush at the middle, and
        // its wash comes and goes with it; nothing switches at once.
        final sinks =
            cast == NeumorphicSurfaceLevel.part ||
            cast == NeumorphicSurfaceLevel.groove;
        final pressedDraw = resolve(NeumorphicSurfaceLevel.groove, standing);
        final raisedDraw = resolve(NeumorphicSurfaceLevel.part, standing);
        final face = TweenAnimationBuilder<(double, double, double, double)>(
          tween: _FaceTween(
            end: (
              focused || held
                  ? 1
                  : under
                  ? neumorphicHoverDepth
                  : 0,
              cast == NeumorphicSurfaceLevel.groove ? 1 : 0,
              live ? 1 : 0,
              focused && !held ? 1 : 0,
            ),
          ),
          duration: motion.state,
          curve: motion.standard,
          builder: (context, value, child) {
            final (focus, sink, wash, keyed) = value;
            final moving = sinks && sink > 0 && sink < 1;
            return CustomPaint(
              painter: _CastPainter(
                moving ? raisedDraw : draw,
                radius ?? _defaultRadius(theme.shapes, cast),
                round,
                c,
                NeumorphicFlatScope.of(context),
                wash.clamp(0.0, 1.0),
                outlined && theme.highContrast,
                moving ? math.max(depression, sink) : depression,
                pressedDraw,
                boundary: boundary,
                border: border,
                fill: look.backgroundColor,
                side: edge,
                elevation: elevation,
                focus: focus.clamp(0.0, 1.0),
                keyed: keyed.clamp(0.0, 1.0),
                extendBelow: extendBelow,
              ),
              child: child,
            );
          },
          child: NeumorphicHolder(
            drawn: draw,
            shape: border,
            padding: safePadding,
            rim: edge == null || edge.style == BorderStyle.none
                ? 0
                : edge.width,
            child: content,
          ),
        );
        // A face of the ground's colour shows only by its shadows, which no reading of pixels can place: a control's,
        // a slot's, a field's or a well's face is marked as one item for ui_core's keyline and label checks. A card
        // and the hero cast hold things judged by their own keylines, so they stay unmarked.
        return switch (cast) {
          NeumorphicSurfaceLevel.slab || NeumorphicSurfaceLevel.casting => face,
          _ => face,
        };
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<NeumorphicSurfaceLevel>('cast', cast))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('round', round, defaultValue: false))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(
        DiagnosticsProperty<bool>('outlined', outlined, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<bool>('boundary', boundary, defaultValue: false),
      )
      ..add(DoubleProperty('depression', depression, defaultValue: 0))
      ..add(DoubleProperty('extendBelow', extendBelow, defaultValue: 0))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'themeStyle',
          themeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        IterableProperty<WidgetState>(
          'states',
          states,
          defaultValue: const <WidgetState>{},
        ),
      )
      ..add(EnumProperty<NeumorphicMerge>('merge', merge, defaultValue: null));
  }
}

/// A raised surface for any content. For a card with a title, use a `NeumorphicCard`. On another surface it is raised
/// only a little.
///
/// ```dart
/// NeumorphicSlab(child: NeumorphicKvRow(label: Text('A label'), value: Text('A value'), isFirst: true))
/// ```
class NeumorphicSlab extends StatelessWidget {
  /// A raised surface round [child].
  const NeumorphicSlab({
    super.key,
    required this.child,
    this.padding,
    this.style,
    this.merge,
  });

  /// The content.
  final Widget child;

  /// The style; it overrides [NeumorphicThemeData.cardStyle].
  final NeumorphicStyle? style;

  /// The space round [child]; null uses [inset].
  final EdgeInsetsGeometry? padding;

  /// How it is drawn on another surface: as one piece with it, or as on the page. Null uses the nearest
  /// [NeumorphicMergeScope], then [NeumorphicThemeData.merges].
  final NeumorphicMerge? merge;

  /// The default space round the content: 20, or 24 in a window of 1024 or wider.
  static EdgeInsets inset(NeumorphicThemeData t) =>
      EdgeInsets.all(t.desk ? 24 : 20);
  @override
  // A slab (a card, a list's section) holds its own keylines: ui_core's keyline check measures every screen built on it.
  Widget build(BuildContext context) => NeumorphicSurface(
    cast: NeumorphicSurfaceLevel.slab,
    style: style,
    themeStyle: NeumorphicTheme.of(context).cardStyle,
    padding: padding ?? inset(NeumorphicTheme.of(context)),
    merge: merge,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<NeumorphicMerge>('merge', merge, defaultValue: null));
  }
}

/// A recessed surface, such as for a chart, a list or a number. Inside another recessed one it only has a line at its
/// edge.
///
/// ```dart
/// NeumorphicWell(padding: const EdgeInsets.all(14), child: NeumorphicStepRow(time: Text('09:00'), title: Text('A step')))
/// ```
class NeumorphicWell extends StatelessWidget {
  /// A recessed surface round [child].
  const NeumorphicWell({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.small = false,
    this.style,
    this.merge,
  });

  /// The content.
  final Widget child;

  /// The space round [child].
  final EdgeInsetsGeometry padding;

  /// The style; it overrides [NeumorphicThemeData.cardStyle].
  final NeumorphicStyle? style;

  /// Whether it has smaller corners, for a small one, such as for a single number.
  final bool small;

  /// How it is drawn on another surface: as one piece with it, or as on the page. Null uses the nearest
  /// [NeumorphicMergeScope], then [NeumorphicThemeData.merges].
  final NeumorphicMerge? merge;
  @override
  Widget build(BuildContext context) => NeumorphicSurface(
    cast: NeumorphicSurfaceLevel.well,
    style: style,
    themeStyle: NeumorphicTheme.of(context).cardStyle,
    radius: small
        ? NeumorphicTheme.of(context).shapes.control
        : NeumorphicTheme.of(context).shapes.well,
    padding: padding,
    merge: merge,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.all(14),
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('small', small, defaultValue: false))
      ..add(EnumProperty<NeumorphicMerge>('merge', merge, defaultValue: null));
  }
}
