// The small marks: the LED, the pigment's words, shape marks, monograms, icon wells, the engraved rule, the look's mark.
// Objects keep their round shape here: nothing in this file holds a sentence.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'helpers/icon_slot.dart';

import 'frames.dart';
import 'component_themes.dart';
import 'shapes.dart';
import 'helpers/geometry.dart';
import 'helpers/inner_shade.dart';
import 'helpers/part_layout.dart';
import 'theme.dart';
import 'helpers/moulded.dart';
import 'styled.dart';
import 'helpers/relief.dart';

class _Paint extends CustomPainter {
  _Paint(this.fn, this.key);
  final void Function(Canvas, Size) fn;
  final Object key;
  @override
  void paint(Canvas canvas, Size size) => fn(canvas, size);
  @override
  bool shouldRepaint(_Paint o) => o.key != key;
}

/// A widget that paints with [fn], and paints again when [key] changes.
Widget neumorphicPaint(
  double? w,
  double? h,
  Object key,
  void Function(Canvas, Size) fn,
) {
  final paint = CustomPaint(painter: _Paint(fn, key));
  return w != null && h != null
      ? neumorphicOwnSize(width: w, height: h, child: paint)
      : SizedBox(width: w, height: h, child: paint);
}

/// A small light in the accent colour, for something that is on. If it is off, leave the light out.
///
/// ```dart
/// NeumorphicLed()
/// ```
class NeumorphicLed extends StatelessWidget {
  /// A light, [size] wide.
  const NeumorphicLed({super.key, this.style, this.size = 8})
    : assert(size > 0);

  /// The width and height.
  final double size;

  /// The style; it overrides [NeumorphicThemeData.markStyle]. Uses only `backgroundColor`, `minimumSize`, `maximumSize`
  /// and `fixedSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.markStyle,
    ], NeumorphicStatesScope.of(context));
    final box = neumorphicSizeOf(look, Size.square(size));
    final tone = look.backgroundColor;
    final flat = NeumorphicFlatScope.of(context);
    return neumorphicPaint(box.width, box.height, (c, box, tone, flat), (
      canvas,
      s,
    ) {
      neumorphicPaintLed(
        canvas,
        s.center(Offset.zero),
        s.shortestSide / 2,
        c,
        flat: flat,
        tone: tone,
      );
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(DoubleProperty('size', size, defaultValue: 8));
  }
}

/// Paints an LED at [at].
void neumorphicPaintLed(
  Canvas canvas,
  Offset at,
  double r,
  NeumorphicColors c, {
  bool flat = false,
  Color? tone,
}) {
  // An app's own colour lights the LED: its glow and its dome in that colour, lit as the pigment's are.
  final glow = tone == null ? c.ledGlow : tone.withValues(alpha: c.ledGlow.a);
  final hi = tone == null
      ? c.markHi
      : Color.lerp(tone, const Color(0xFFFFFFFF), .3)!;
  if (!flat) canvas.drawCircle(at, r + 3, neumorphicFillPaint(glow));
  final box = Rect.fromCircle(center: at, radius: r);
  canvas.drawCircle(
    at,
    r,
    Paint()
      ..isAntiAlias = true
      ..shader = neumorphicRadialGradient(
        box,
        c.litAcross(.35),
        .35,
        [hi, tone ?? c.mark],
        const [0, .7],
      ),
  );
}

/// A short text in the accent colour, for something that is on, such as "On, 30%".
///
/// ```dart
/// NeumorphicLiveText('On, 30%', icon: Icon(NeumorphicGlyphs.flame))
/// ```
class NeumorphicLiveText extends StatelessWidget {
  /// A text that says [text].
  const NeumorphicLiveText(
    this.text, {
    super.key,
    this.style,
    this.icon,
    this.large = false,
    this.led = false,
    this.onTint = false,
  });

  /// The text.
  final String text;

  /// An icon before the text.
  final Widget? icon;

  /// Whether the text is larger.
  final bool large;

  /// Whether an LED is before the text.
  final bool led;

  /// Whether it is on a tint of the accent colour. The text then has a stronger colour.
  final bool onTint;

  /// The style; it overrides [NeumorphicThemeData.labelStyle]. Uses only `foregroundColor`, `textStyle` and `iconSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.labelStyle,
    ], NeumorphicStatesScope.of(context));
    final ink =
        look.foregroundColor ?? (onTint ? c.pigmentTextOnTint : c.pigmentText);
    final type = (large ? t.textTheme.caption : t.textTheme.micro)
        .copyWith(fontWeight: large ? FontWeight.w600 : FontWeight.w700)
        .merge(look.textStyle)
        .copyWith(color: ink);
    final parts = [
      if (led) const NeumorphicLed(),
      if (icon != null)
        neumorphicIconSlot(
          icon,
          size: look.iconSize ?? (large ? 16 : 14),
          color: ink,
        ),
      Text(text, style: type.tabular),
    ];
    return NeumorphicFitRow(
      fill: parts.length - 1,
      shrink: true,
      gap: led ? 8 : 4,
      children: parts,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('text', text))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('large', large, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('led', led, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('onTint', onTint, defaultValue: false));
  }
}

/// The shape of a [NeumorphicShapeMark].
enum NeumorphicMarkShape {
  /// A filled circle.
  solid,

  /// A ring.
  ring,

  /// A circle with one half filled.
  half,
}

/// A small mark for a category, such as one of several calendars. Categories differ by the shape, not by a colour.
///
/// ```dart
/// NeumorphicShapeMark(NeumorphicMarkShape.ring)
/// ```
class NeumorphicShapeMark extends StatelessWidget {
  /// A mark with [shape].
  const NeumorphicShapeMark(this.shape, {super.key, this.style, this.size = 10})
    : assert(size > 0);

  /// The shape.
  final NeumorphicMarkShape shape;

  /// The width and height.
  final double size;

  /// The style; it overrides [NeumorphicThemeData.markStyle]. Uses only `foregroundColor`, `minimumSize`, `maximumSize`
  /// and `fixedSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.markStyle,
    ], NeumorphicStatesScope.of(context));
    final ink = look.foregroundColor ?? c.textSecondary;
    final box = neumorphicSizeOf(look, Size.square(size));
    return neumorphicPaint(box.width, box.height, (ink, shape, box), (
      canvas,
      s,
    ) {
      final mid = s.center(Offset.zero);
      final r = s.shortestSide / 2;
      switch (shape) {
        case NeumorphicMarkShape.solid:
          canvas.drawCircle(mid, r, neumorphicFillPaint(ink));
        case NeumorphicMarkShape.ring:
          canvas.drawCircle(mid, r - 1, neumorphicStrokePaint(ink, 2));
        case NeumorphicMarkShape.half:
          canvas.drawCircle(mid, r - 1, neumorphicStrokePaint(ink, 2));
          canvas.drawPath(
            Path()
              ..addArc(Rect.fromCircle(center: mid, radius: r), 1.5708, 3.14159)
              ..close(),
            neumorphicFillPaint(ink),
          );
      }
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<NeumorphicMarkShape>('shape', shape))
      ..add(DoubleProperty('size', size, defaultValue: 10));
  }
}

/// The initials of a person in a small raised circle. For a picture of a person, use a [NeumorphicAvatar].
///
/// ```dart
/// NeumorphicMonogram('MA', led: true)
/// ```
class NeumorphicMonogram extends StatelessWidget {
  /// A circle with [initials].
  const NeumorphicMonogram(
    this.initials, {
    super.key,
    this.size = 36,
    this.led = false,
    this.style,
  }) : assert(size > 0);

  /// The style; it overrides [NeumorphicThemeData.avatarStyle].
  final NeumorphicStyle? style;

  /// The initials.
  final String initials;

  /// The width and height.
  final double size;

  /// Whether it has an LED, such as for a person who is online.
  final bool led;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([style, t.avatarStyle], const {});
    final words = t.textTheme.micro
        .copyWith(fontWeight: FontWeight.w700, color: t.colors.textSecondary)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final measure = TextPainter(
      text: TextSpan(text: initials, style: words),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    var diameter = size.clamp(
      math.max(measure.width, measure.height) + 8,
      double.infinity,
    );
    var shape = look.shape;
    final pad =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: 4);
    diameter = math.max(
      diameter,
      math.max(look.minimumSize?.width ?? 0, look.minimumSize?.height ?? 0),
    );
    if (shape is NeumorphicCircleBorder) {
      diameter = math.max(
        diameter,
        math.max(
              measure.width + pad.horizontal,
              measure.height + pad.vertical,
            ) *
            math.sqrt2,
      );
    } else if (shape != null) {
      final inset = shape.dimensions.resolve(Directionality.of(context));
      diameter = math.max(
        diameter,
        math.max(
          measure.width + pad.horizontal + inset.horizontal,
          measure.height + pad.vertical + inset.vertical,
        ),
      );
    }
    if (shape is NeumorphicBorder) shape = shape.fit(Size.square(diameter));
    measure.dispose();
    return neumorphicOwnSize(
      width: diameter,
      height: diameter,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          NeumorphicSurface(
            style: style,
            themeStyle: t.avatarStyle,
            shape: shape,
            cast: NeumorphicSurfaceLevel.part,
            round: true,
            child: Center(
              child: Padding(
                padding: pad,
                child: Text(initials, maxLines: 1, style: words),
              ),
            ),
          ),
          if (led)
            const PositionedDirectional(
              end: -1,
              bottom: 0,
              child: NeumorphicLed(),
            ),
        ],
      ),
    );
  }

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
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 36))
      ..add(DiagnosticsProperty<bool>('led', led, defaultValue: false));
  }
}

/// An icon in a small recessed circle. With [live] it has the accent colour, for something that is on.
///
/// ```dart
/// NeumorphicIconWell(Icon(NeumorphicGlyphs.lock), live: true)
/// ```
class NeumorphicIconWell extends StatelessWidget {
  /// A circle with [icon].
  const NeumorphicIconWell(
    this.icon, {
    super.key,
    this.live = false,
    this.size = 44,
    this.square = false,
    this.style,
  }) : assert(size > 0);

  /// The style; it overrides [NeumorphicThemeData.iconButtonStyle].
  final NeumorphicStyle? style;

  /// The icon.
  final Widget icon;

  /// Whether it is on, so that the icon has the accent colour.
  final bool live;

  /// The width and height.
  final double size;

  /// Whether it is a square with round corners, such as for music or a kind of file.
  final bool square;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context), c = t.colors;
    final look = neumorphicStyleOf(
      [style, t.iconButtonStyle],
      {if (live) WidgetState.selected},
    );
    // The glyph grows with the reader's text, as the words beside it do, and the well grows round it, keeping its
    // ring: at twice the text a 20 glyph is 40, in a 64 well.
    final base = look.iconSize ?? size * .46;
    final glyph = MediaQuery.textScalerOf(context).scale(base);
    final diameter = math.max(
      math.max(size, glyph + size - base),
      math.max(look.minimumSize?.width ?? 0, look.minimumSize?.height ?? 0),
    );
    var shape = look.shape ?? (square ? null : t.shapes.circle());
    if (shape is NeumorphicBorder) shape = shape.fit(Size.square(diameter));
    return neumorphicOwnSize(
      width: diameter,
      height: diameter,
      child: NeumorphicSurface(
        style: style,
        themeStyle: t.iconButtonStyle,
        shape: shape,
        states: {if (live) WidgetState.selected},
        cast: NeumorphicSurfaceLevel.groove,
        round: !square,
        radius: square ? t.shapes.control : null,
        live: live,
        child: Center(
          child: neumorphicIconSlot(
            icon,
            size: glyph,
            color: look.foregroundColor ?? (live ? c.mark : c.textSecondary),
          ),
        ),
      ),
    );
  }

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
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(DoubleProperty('size', size, defaultValue: 44))
      ..add(DiagnosticsProperty<bool>('square', square, defaultValue: false));
  }
}

/// Neumorphism's logo.
///
/// ```dart
/// NeumorphicBrandMark(size: 36)
/// ```
class NeumorphicBrandMark extends StatelessWidget {
  /// The logo, [size] wide.
  const NeumorphicBrandMark({super.key, this.style, this.size = 36})
    : assert(size > 0);

  /// Its width and height.
  final double size;

  /// The style; it overrides [NeumorphicThemeData.markStyle]. Uses only `backgroundColor`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.markStyle,
    ], NeumorphicStatesScope.of(context));
    final box = neumorphicSizeOf(look, Size.square(size));
    final relief = neumorphicElevation(t, look);
    final fill = look.backgroundColor;
    final flat = NeumorphicFlatScope.of(context);
    return neumorphicPaint(
      box.width,
      box.height,
      (c, box, relief, fill, flat),
      (canvas, s) {
        final mid = s.center(Offset.zero);
        final k = s.shortestSide / 36;
        neumorphicPaintCast(
          canvas,
          neumorphicOval(Offset.zero & s),
          NeumorphicDraw.part,
          c,
          flat: flat,
          base: fill,
          elevation: relief,
        );
        neumorphicPaintPressed(
          canvas,
          neumorphicOval(Rect.fromCircle(center: mid, radius: 8 * k)),
          c,
          light: (const Offset(-2, -2), 4),
          dark: (const Offset(2, 2), 4),
          flat: flat,
          base: fill,
          // The dimple keeps the relief's own pair: an app's shadows are the cap's.
          elevation: NeumorphicReliefDepth(
            depth: relief.depth,
            strength: relief.strength,
            blur: relief.blur,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(DoubleProperty('size', size, defaultValue: 36));
  }
}

/// A quiet mark in place of a picture, or while a page loads.
///
/// ```dart
/// NeumorphicMark(size: 44)
/// ```
class NeumorphicMark extends StatelessWidget {
  /// A mark, [size] wide.
  const NeumorphicMark({super.key, this.style, this.size = 44})
    : assert(size > 0);

  /// The width and height.
  final double size;

  /// The style; it overrides [NeumorphicThemeData.markStyle]. Uses only `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth` and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.markStyle,
    ], NeumorphicStatesScope.of(context));
    final box = neumorphicSizeOf(look, Size.square(size));
    final relief = neumorphicElevation(t, look);
    final flat = NeumorphicFlatScope.of(context);
    return neumorphicPaint(box.width, box.height, (c, box, relief, flat), (
      canvas,
      s,
    ) {
      neumorphicPaintDimple(
        canvas,
        s.center(Offset.zero),
        s.shortestSide / 2,
        c,
        flat: flat,
        elevation: relief,
      );
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(DoubleProperty('size', size, defaultValue: 44));
  }
}

/// Paints the mark of a [NeumorphicMark] at [at].
void neumorphicPaintDimple(
  Canvas canvas,
  Offset at,
  double r,
  NeumorphicColors c, {
  bool flat = false,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  final outer = Rect.fromCircle(center: at, radius: r);
  // The moat takes the relief; an app's own shadows are the dome's, the mark's raised face.
  final moat = NeumorphicReliefDepth(
    depth: elevation.depth,
    strength: elevation.strength,
    blur: elevation.blur,
  );
  neumorphicPaintPressed(
    canvas,
    neumorphicOval(outer),
    c,
    light: (const Offset(-2, -2), 5),
    dark: (const Offset(2, 2), 5),
    flat: flat,
    elevation: moat,
  );
  if (flat) canvas.drawCircle(at, r - .5, neumorphicStrokePaint(c.quiet, 1));
  final dome = Rect.fromCircle(center: at, radius: r * .58);
  neumorphicPaintDome(
    canvas,
    dome,
    c,
    flat: flat,
    light: 3,
    dark: 4,
    elevation: elevation,
  );
}

/// Paints a raised round cap in [box], such as on a knob.
void neumorphicPaintDome(
  Canvas canvas,
  Rect box,
  NeumorphicColors c, {
  bool flat = false,
  double light = 3,
  double dark = 4,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  neumorphicPaintRaised(
    canvas,
    neumorphicOval(box),
    c,
    light: (Offset(-light, -light), light * 2.3),
    dark: (Offset(dark, dark), dark * 2.5),
    lightColor: c.highlightSoft,
    surface: neumorphicRadialGradient(
      box,
      c.litAcross(.34),
      .28,
      [c.domeLight, c.domeMid, c.domeDark],
      const [0, .5, 1],
    ),
    flat: flat,
    elevation: elevation,
  );
  if (flat) canvas.drawOval(box.deflate(.5), neumorphicStrokePaint(c.quiet, 1));
}

/// A thin line between two rows. For one with space round it, use a `NeumorphicDivider`.
///
/// ```dart
/// NeumorphicEngraved()
/// ```
class NeumorphicEngraved extends StatelessWidget {
  /// A thin line.
  const NeumorphicEngraved({super.key, this.style});

  /// The style; it overrides [NeumorphicThemeData.dividerStyle]. Uses only `side`.
  final NeumorphicStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.dividerStyle,
    ], NeumorphicStatesScope.of(context));
    // A style's side is the crease: its width and its colour; the catch-light under it stays the wall's.
    final side = look.side;
    final width = side?.width ?? neumorphicRuleWidth;
    final crease = side?.color;
    final flat = NeumorphicFlatScope.of(context);
    return LimitedBox(
      maxWidth: 0,
      child: SizedBox(
        width: double.infinity,
        child: neumorphicPaint(null, 2 * width, (c, flat, width, crease), (
          canvas,
          s,
        ) {
          neumorphicPaintEngraved(
            canvas,
            Offset.zero,
            s.width,
            c,
            flat: flat,
            thickness: width,
            crease: crease,
          );
        }),
      ),
    );
  }
}

/// Paints a thin line from [at], [width] long.
void neumorphicPaintEngraved(
  Canvas canvas,
  Offset at,
  double width,
  NeumorphicColors c, {
  bool flat = false,
  double thickness = 1,
  Color? crease,
}) {
  canvas.drawRect(
    at & Size(width, thickness),
    neumorphicFillPaint(crease ?? (flat ? c.quiet : c.crease)),
  );
  if (!flat) {
    canvas.drawRect(
      (at + Offset(0, thickness)) & Size(width, thickness),
      neumorphicFillPaint(c.innerHighlight),
    );
  }
}
