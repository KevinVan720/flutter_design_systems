// The print devices: Ben-Day dots, action lines and outlined lettering. All vector, all whole-pixel, none of it animated.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show rawWithKeySigns, tileShader, upperCaseFor;

import 'parts/geometry.dart';
import 'parts/lettering.dart'
    show ComicPrintBackground, comicMarkedPitch, comicRightToLeftScript;
import 'theme.dart';
import 'ink.dart' show ComicDots, ComicScreen;
import 'knobs.dart';

/// What a pattern without a child fills.
const Widget _empty = LimitedBox(
  maxWidth: 320,
  maxHeight: 120,
  child: SizedBox.expand(),
);

/// A grid of dots in whole device pixels, for a painter of your own.
///
/// The distance between the dots is rounded for this.
class ComicScreenGrid {
  /// Creates a [ComicScreenGrid].
  ComicScreenGrid(
    double pitch,
    double radius,
    this.dpr, {
    this.staggered = true,
    double rowFactor = .5,
  }) : devicePitch = _snap(pitch * dpr, staggered),
       deviceRow = math.max(
         1,
         (_snap(pitch * dpr, staggered) * rowFactor).round(),
       ),
       radius = radius * _snap(pitch * dpr, staggered) / (pitch * dpr);

  /// The device's pixel ratio, from `MediaQuery.devicePixelRatioOf`.
  final double dpr;

  /// The radius of a dot, in logical pixels.
  final double radius;

  /// The distance between the dots in a row, in device pixels.
  final int devicePitch;

  /// The distance between the rows, in device pixels.
  final int deviceRow;

  /// Whether every second row is moved by half of the distance.
  final bool staggered;
  static int _snap(double device, bool even) {
    final d = math.max(2.0, device);
    return even ? math.max(2, (d / 2).round() * 2) : d.round();
  }

  /// The distance between the dots in a row, in logical pixels.
  double get pitch => devicePitch / dpr;

  /// The distance between the rows, in logical pixels.
  double get row => deviceRow / dpr;

  /// The centres of the dots in [size], x and y in turn, in device pixels.
  Float32List _deviceCentres(Size size) {
    final out = <double>[];
    final reach = radius * dpr;
    final half = devicePitch ~/ 2;
    final lastX = size.width * dpr + reach, lastY = size.height * dpr + reach;
    for (var j = 0; j * deviceRow < lastY; j++) {
      final shift = staggered && j.isOdd ? half : 0;
      for (var i = 0; i * devicePitch + shift < lastX; i++) {
        out
          ..add((i * devicePitch + shift).toDouble())
          ..add((j * deviceRow).toDouble());
      }
    }
    return Float32List.fromList(out);
  }

  /// The centres of the dots in [size], x and y in turn, in logical pixels.
  Float32List points(Size size) {
    final device = _deviceCentres(size);
    return Float32List.fromList([for (final v in device) v / dpr]);
  }

  /// Fills [rect] with the dots.
  void paint(Canvas canvas, Rect rect, Color color) {
    if (rect.isEmpty || color.a == 0) return;
    canvas
      ..save()
      ..translate(rect.left, rect.top)
      ..drawRect(
        Offset.zero & rect.size,
        Paint()
          ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
          ..shader = tileShader(
            (ComicScreenGrid, devicePitch, deviceRow, radius, staggered),
            size: Size(pitch, staggered ? 2 * row : row),
            pixelRatio: dpr,
            draw: (canvas) {
              final dot = Paint()..color = const Color(0xFFFFFFFF);
              canvas.drawCircle(Offset.zero, radius, dot);
              if (staggered) {
                canvas.drawCircle(Offset(pitch / 2, row), radius, dot);
              }
            },
          ),
      )
      ..restore();
  }
}

class _ScreenPainter extends CustomPainter {
  _ScreenPainter(
    this.color,
    this.pitch,
    this.radius,
    this.dpr,
    this.staggered,
    this.rowFactor,
    this.screen,
  );
  final Color color;
  final double pitch, radius, dpr, rowFactor;
  final bool staggered;
  final ComicScreen screen;
  @override
  void paint(Canvas canvas, Size size) => screen.paint(
    canvas,
    Offset.zero & size,
    color,
    dpr: dpr,
    pitch: pitch,
    radius: radius,
    staggered: staggered,
    rowFactor: rowFactor,
  );
  @override
  bool shouldRepaint(_ScreenPainter o) =>
      o.color != color ||
      o.screen != screen ||
      o.pitch != pitch ||
      o.radius != radius ||
      o.dpr != dpr ||
      o.staggered != staggered ||
      o.rowFactor != rowFactor;
}

/// A dotted area, or one in the pattern of the theme, for a drawing.
///
/// Don't put text on it without a background.
///
/// ```dart
/// ComicBenDay(color: t.colors.dotTint, pitch: 9, radius: 2.4)
/// ```
class ComicBenDay extends StatelessWidget {
  /// Creates a [ComicBenDay].
  const ComicBenDay({
    super.key,
    required this.color,
    this.pitch = 9,
    this.radius = 2.2,
    this.staggered = true,
    this.rowFactor = .5,
    this.screen,
    this.child,
  });

  /// The colour of the dots.
  final Color color;

  /// The pattern; [ComicThemeData.screen] when null.
  final ComicScreen? screen;

  /// The distance between the dots, in logical pixels.
  final double pitch;

  /// The radius of a dot, in logical pixels.
  final double radius;

  /// The distance between the rows, as a multiple of [pitch].
  final double rowFactor;

  /// Whether every second row is moved by half of [pitch].
  final bool staggered;

  /// The content.
  final Widget? child;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _ScreenPainter(
        color,
        pitch,
        radius,
        MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
        staggered,
        rowFactor,
        screen ?? ComicTheme.maybeOf(context)?.screen ?? const ComicDots(),
      ),
      isComplex: true,
      child: child == null ? _empty : RepaintBoundary(child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color))
      ..add(
        DiagnosticsProperty<ComicScreen>('screen', screen, defaultValue: null),
      )
      ..add(DoubleProperty('pitch', pitch, defaultValue: 9))
      ..add(DoubleProperty('radius', radius, defaultValue: 2.2))
      ..add(DoubleProperty('rowFactor', rowFactor, defaultValue: .5))
      ..add(
        FlagProperty(
          'staggered',
          value: staggered,
          ifFalse: 'staggered: false',
          defaultValue: true,
        ),
      );
  }
}

/// Dots that get smaller away from a point, for a cover.
class ComicDotFade {
  /// Creates a [ComicDotFade].
  const ComicDotFade(this.from, this.reach, this.most, this.color);

  /// The point where the dots are largest.
  final Offset from;

  /// The distance at which there are no more dots.
  final double reach;

  /// The radius of the largest dots.
  final double most;

  /// The colour of the dots.
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is ComicDotFade &&
      other.from == from &&
      other.reach == reach &&
      other.most == most &&
      other.color == color;

  @override
  int get hashCode => Object.hash(from, reach, most, color);
}

class _CoverPainter extends CustomPainter {
  _CoverPainter(
    this.ground,
    this.ray,
    this.origin,
    this.fades,
    this.dpr,
    this.design,
    this.wedges,
  );
  final Color? ground;
  final Color ray;
  final Offset origin;
  final List<ComicDotFade> fades;
  final double dpr;
  final Size design;
  final int wedges;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.save();
    canvas.clipRect(r);
    if (ground != null) canvas.drawRect(r, comicFillPaint(ground!));
    // As an SVG's `slice`: the design's box covers this one, centred.
    final k = math.max(s.width / design.width, s.height / design.height);
    final x0 = (s.width - design.width * k) / 2;
    final y0 = (s.height - design.height * k) / 2;
    final c = Offset(x0 + origin.dx * k, y0 + origin.dy * k);
    final far = math.sqrt(s.width * s.width + s.height * s.height) + c.distance;
    final wedge = Path();
    for (var i = 0; i < wedges; i++) {
      final a0 = 2 * math.pi * (2 * i) / (2 * wedges);
      final a1 = 2 * math.pi * (2 * i + 1) / (2 * wedges);
      wedge
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + far * math.cos(a0), c.dy + far * math.sin(a0))
        ..lineTo(c.dx + far * math.cos(a1), c.dy + far * math.sin(a1))
        ..close();
    }
    canvas.drawPath(wedge, comicFillPaint(ray));
    if (fades.isNotEmpty) {
      // A 60-degree screen on whole device pixels. Radii in five steps, so each step is one draw.
      final pitch = 13 * k;
      final grid = ComicScreenGrid(pitch, 1, dpr, rowFactor: .866);
      for (final f in fades) {
        final at = Offset(x0 + f.from.dx * k, y0 + f.from.dy * k);
        final reach = f.reach * k, most = f.most * k;
        final buckets = <int, List<double>>{};
        final half = grid.pitch / 2;
        var j = 0;
        for (var y = 0.0; y < s.height + most; y += grid.row, j++) {
          for (
            var x = j.isOdd ? half : 0.0;
            x < s.width + most;
            x += grid.pitch
          ) {
            final d = (Offset(x, y) - at).distance;
            if (d >= reach) continue;
            final v = math.pow(1 - d / reach, 1.2) * most;
            if (v < .35 * k) continue;
            final key = (v / most * 6).ceil().clamp(1, 6);
            (buckets[key] ??= [])
              ..add(x)
              ..add(y);
          }
        }
        for (final b in buckets.entries) {
          canvas.drawRawPoints(
            ui.PointMode.points,
            Float32List.fromList(b.value),
            Paint()
              ..color = f.color
              ..strokeCap = StrokeCap.round
              ..strokeWidth = 2 * most * b.key / 6,
          );
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CoverPainter o) =>
      o.ground != ground ||
      o.ray != ray ||
      o.origin != origin ||
      o.dpr != dpr ||
      o.design != design ||
      o.wedges != wedges ||
      !listEquals(o.fades, fades);
}

/// The background of a cover: rays from one point, with dots in two corners.
///
/// Don't put small text on it without a background.
///
/// ```dart
/// ComicCoverPrint(child: ComicLettering('Volume one', style: ComicLetteringStyle.title))
/// ```
class ComicCoverPrint extends StatelessWidget {
  /// Creates a [ComicCoverPrint].
  const ComicCoverPrint({
    super.key,
    this.origin = const Offset(640, 210),
    this.dots = true,
    this.wedges = 30,
    this.child,
  });

  /// The point of the rays, in an area of 900 by 520.
  final Offset origin;

  /// Whether there are dots in two corners.
  final bool dots;

  /// The number of rays.
  final int wedges;

  /// The content.
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    final c = ComicTheme.of(context).colors;
    return RepaintBoundary(
      child: CustomPaint(
        isComplex: true,
        painter: _CoverPainter(
          c.cover,
          c.coverRay,
          origin,
          dots
              ? [
                  ComicDotFade(const Offset(0, 520), 520, 4.6, c.coverDot),
                  ComicDotFade(
                    const Offset(900, 0),
                    360,
                    4.0,
                    c.coverDotSecondary,
                  ),
                ]
              : const [],
          MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
          const Size(900, 520),
          wedges,
        ),
        child: child == null
            ? _empty
            : ComicPrintBackground(c.cover, child: child!),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Offset>(
          'origin',
          origin,
          defaultValue: const Offset(640, 210),
        ),
      )
      ..add(
        FlagProperty(
          'dots',
          value: dots,
          ifFalse: 'dots: false',
          defaultValue: true,
        ),
      )
      ..add(IntProperty('wedges', wedges, defaultValue: 30));
  }
}

/// Rays from one point, without dots.
///
/// ```dart
/// ComicActionLines(color: t.colors.ray, child: drawing)
/// ```
class ComicActionLines extends StatelessWidget {
  /// Creates a [ComicActionLines].
  const ComicActionLines({
    super.key,
    this.color,
    this.background,
    this.origin = const Offset(520, 330),
    this.wedges = 30,
    this.child,
  });

  /// The colour of the rays; [ComicColors.ray] when null.
  final Color? color;

  /// The colour behind the rays; null for none.
  final Color? background;

  /// The point of the rays, in an area of 900 by 520.
  final Offset origin;

  /// The number of rays.
  final int wedges;

  /// The content.
  final Widget? child;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      isComplex: true,
      painter: _CoverPainter(
        background,
        color ?? ComicTheme.of(context).colors.ray,
        origin,
        const [],
        MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
        const Size(900, 520),
        wedges,
      ),
      child: child == null
          ? _empty
          : ComicPrintBackground(
              background ?? ComicTheme.of(context).colors.card,
              child: child!,
            ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('background', background, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'origin',
          origin,
          defaultValue: const Offset(520, 330),
        ),
      )
      ..add(IntProperty('wedges', wedges, defaultValue: 30));
  }
}

/// The outline of a [ComicLettering] and the layers behind its letters.
@immutable
class ComicLetteringStyle {
  /// Creates a [ComicLetteringStyle].
  const ComicLetteringStyle({this.outline = 0, this.layers = const []});

  /// The width of the outline.
  final double outline;

  /// The layers behind the letters, the nearest first: how far each is moved
  /// along and down, the width of its outline, and its colour, `line`, `drama`
  /// or `act`.
  final List<(double, double, double, String)> layers;

  /// For the name of a comic, with two layers.
  static const masthead = ComicLetteringStyle(
    outline: 3.8,
    layers: [(6, 6, 2, 'drama'), (9.2, 9.2, 2, 'line')],
  );

  /// For a large title.
  static const title = ComicLetteringStyle(
    outline: 2.9,
    layers: [(5.5, 5.5, 1, 'line')],
  );

  /// For the line below a title on a cover.
  static const subtitle = ComicLetteringStyle(
    outline: 2.4,
    layers: [(3, 4, 0, 'line')],
  );

  /// For a large sound effect.
  static const sfx = ComicLetteringStyle(
    outline: 2.4,
    layers: [(4, 4, 0, 'drama'), (5, 5, 0, 'line')],
  );

  /// For a small sound effect.
  static const pow = ComicLetteringStyle(
    outline: 1.9,
    layers: [(2, 3, 0, 'line')],
  );

  /// For the name of the app in the top bar.
  static const logo = ComicLetteringStyle(
    outline: 2.4,
    layers: [(3.5, 3.5, 1, 'act'), (5, 4.5, 1, 'line')],
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComicLetteringStyle &&
          other.outline == outline &&
          listEquals(other.layers, layers);

  @override
  int get hashCode => Object.hash(outline, Object.hashAll(layers));
}

/// Large letters with an outline and a print, for a title or a sound effect.
/// They are shown in capitals.
///
/// ```dart
/// ComicLettering('Volume one', size: 60, fill: t.colors.paper, style: ComicLetteringStyle.title)
/// ```
class ComicLettering extends LeafRenderObjectWidget {
  /// Creates a [ComicLettering].
  const ComicLettering(
    this.text, {
    super.key,
    this.size = 60,
    this.fill,
    this.style = ComicLetteringStyle.title,
    this.lineHeight = .95,
    this.tracking = .035,
    this.fit = false,
    this.align = TextAlign.start,
    this.spans,
    this.outline,
    this.slant = 0,
  });

  /// The text.
  final String text;

  /// The outline of the letters, in place of that of [style]; [BorderSide.none]
  /// for none.
  final BorderSide? outline;

  /// How much the letters lean, from 0; 0.2 is as much as italics.
  final double slant;

  /// The font size.
  final double size;

  /// The line height, as a multiple of the font size.
  final double lineHeight;

  /// The space between the letters, as a multiple of the font size.
  final double tracking;

  /// The colour of the letters; [ComicColors.paper] when null.
  final Color? fill;

  /// The outline and the layers behind the letters.
  final ComicLetteringStyle style;

  /// Whether it gets smaller so that it fits on one line.
  final bool fit;

  /// How the text is aligned.
  final TextAlign align;

  /// Words with a colour each, shown in place of [text].
  final List<(String, Color)>? spans;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderComicLettering(
          this,
          ComicTheme.of(context).colors,
          Directionality.of(context),
          ComicTheme.of(context).typeface,
        )
        .._printGround = ComicPrintBackground.of(context)
        .._locale = Localizations.maybeLocaleOf(context);
  @override
  void updateRenderObject(
    BuildContext context,
    RenderComicLettering renderObject,
  ) {
    renderObject
      .._printGround = ComicPrintBackground.of(context)
      .._locale = Localizations.maybeLocaleOf(context);
    renderObject.update(
      this,
      ComicTheme.of(context).colors,
      Directionality.of(context),
      ComicTheme.of(context).typeface,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(DoubleProperty('size', size, defaultValue: 60))
      ..add(DoubleProperty('lineHeight', lineHeight, defaultValue: .95))
      ..add(DoubleProperty('tracking', tracking, defaultValue: .035))
      ..add(ColorProperty('fill', fill, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicLetteringStyle>(
          'style',
          style,
          defaultValue: ComicLetteringStyle.title,
        ),
      )
      ..add(FlagProperty('fit', value: fit, ifTrue: 'fit', defaultValue: false))
      ..add(
        EnumProperty<TextAlign>('align', align, defaultValue: TextAlign.start),
      )
      ..add(
        IterableProperty<(String, Color)>('spans', spans, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<BorderSide>('outline', outline, defaultValue: null),
      )
      ..add(DoubleProperty('slant', slant, defaultValue: 0));
  }
}

/// The render object of a [ComicLettering].
class RenderComicLettering extends RenderBox
    with RelayoutWhenSystemFontsChangeMixin {
  /// Creates a [RenderComicLettering].
  RenderComicLettering(
    ComicLettering widget,
    ComicColors colors,
    TextDirection direction, [
    ComicTypeface typeface = ComicTypeface.look,
  ]) : _w = widget,
       _c = colors,
       _dir = direction,
       _typeface = typeface;
  ComicLettering _w;
  ComicColors _c;
  TextDirection _dir;
  ComicTypeface _typeface;
  Color? _printGround;
  // The language the lettering stands in, for its capitals.
  Locale? _locale;
  final List<(TextPainter, Offset)> _layers = [];

  /// The number of layers that are painted.
  int get layerCount => _layers.length;

  /// Changes the widget, the colours and the text direction.
  void update(
    ComicLettering w,
    ComicColors c,
    TextDirection dir, [
    ComicTypeface? typeface,
  ]) {
    _w = w;
    _c = c;
    _dir = dir;
    _typeface = typeface ?? _typeface;
    markNeedsLayout();
  }

  Color _layerInk(String name) => switch (name) {
    'drama' => _c.drama,
    'act' => _c.primary,
    'caption' => _c.caption,
    _ => _c.outline,
  };

  // Words in a right-to-left script stand in the text face: the lettering face has none of their letters, and its
  // slanted "!" sat over the script's last letter.
  bool get _script => comicRightToLeftScript(_w.text);

  TextStyle _style(double size, Color? color, Paint? foreground) => TextStyle(
    inherit: false,
    fontFamily: _script
        ? _typeface.text.fontFamily
        : _typeface.display.fontFamily,
    // A glyph the lettering face lacks (Arabic, Cyrillic, an accent) comes from the text face, then the platform's
    // own fonts, as the theme's lettering does: never a box.
    fontFamilyFallback: rawWithKeySigns(switch (_typeface.text.fontFamily) {
      null => null,
      final text => [text],
    }),
    fontSize: size,
    height: _height(size),
    letterSpacing: _script ? 0 : size * _w.tracking,
    fontWeight: _script ? FontWeight.w700 : FontWeight.w400,
    color: foreground == null ? color : null,
    foreground: foreground,
    leadingDistribution: TextLeadingDistribution.even,
  );

  // Lettering whose marks reach past a plain capital (an acute, a stacked Vietnamese tone) gets the leading they need
  // in the look's own face, so they never cut into the line above.
  double _height(double size) {
    final pitch =
        _script ||
            _typeface.display.fontFamily !=
                ComicTypeface.look.display.fontFamily
        ? null
        : comicMarkedPitch(
            _w.spans?.map((s) => s.$1).join(' ') ?? _w.text,
            locale: _locale,
          );
    if (pitch != null && pitch > _w.lineHeight) {
      return (size * pitch).ceilToDouble() / size;
    }
    return ((size * _w.lineHeight).roundToDouble() - .01) / size;
  }

  InlineSpan _span(double size, Color? color, Paint? foreground) {
    final s = _w.spans;
    if (s == null) {
      return TextSpan(
        text: upperCaseFor(_w.text, _locale),
        style: _style(size, color ?? _w.fill ?? _c.paper, foreground),
      );
    }
    return TextSpan(
      style: _style(size, _w.fill ?? _c.paper, foreground),
      children: [
        for (final (words, ink) in s)
          TextSpan(
            text: upperCaseFor(words, _locale),
            style: foreground == null ? TextStyle(color: color ?? ink) : null,
          ),
      ],
    );
  }

  TextPainter _painter(
    double size,
    double max,
    Color? color,
    Paint? foreground,
  ) => TextPainter(
    text: _span(size, color, foreground),
    textDirection: _dir,
    textAlign: _w.align,
  )..layout(maxWidth: max);

  void _clear() {
    for (final (p, _) in _layers) {
      p.dispose();
    }
    _layers.clear();
  }

  (double, Size) _measure(BoxConstraints c) {
    var size = _w.size;
    final max = c.maxWidth.isFinite ? c.maxWidth : 100000.0;
    final tp = _painter(size, _w.fit ? 100000.0 : max, _c.paper, null);
    final natural = tp.width;
    tp.dispose();
    if (_w.fit && natural > max && max > 0) size = size * max / natural;
    final p2 = _painter(size, max, _c.paper, null);
    final own = Size(_w.fit || !c.hasTightWidth ? p2.width : max, p2.height);
    p2.dispose();
    return (size, c.constrain(own));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _measure(constraints).$2;

  @override
  void performLayout() {
    final (fontSize, own) = _measure(constraints);
    size = own;
    _clear();
    final max = constraints.maxWidth.isFinite ? constraints.maxWidth : 100000.0;
    final k = fontSize / _w.size;
    final s = _w.style;
    for (final (x, y, sw, ink) in s.layers.reversed) {
      final color = _layerInk(ink);
      // The print falls toward the end, as every print in Comic does: right in LTR, left in RTL.
      final at = Offset((_dir == TextDirection.rtl ? -x : x) * k, y * k);
      // Each layer is a solid print of the glyphs, as a stacked text-shadow is; its own stroke fattens that print.
      // Drawn as the stroke alone it read as a hollow echo, a misregistration, with the ground showing through.
      _layers.add((_painter(fontSize, max, color, Paint()..color = color), at));
      if (sw > 0) {
        _layers.add((
          _painter(
            fontSize,
            max,
            color,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = sw * k
              ..strokeJoin = StrokeJoin.round,
          ),
          at,
        ));
      }
    }
    final contour = _w.outline;
    final outline = contour == null
        ? s.outline
        : contour.style == BorderStyle.none
        ? 0.0
        : contour.width;
    final line = contour?.color ?? _c.outline;
    if (outline > 0) {
      _layers.add((
        _painter(
          fontSize,
          max,
          line,
          Paint()
            ..color = line
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2 * outline * k
            ..strokeJoin = StrokeJoin.round,
        ),
        Offset.zero,
      ));
    }
    _layers.add((_painter(fontSize, max, null, null), Offset.zero));
  }

  /// The width of the longest line before it wraps.
  @internal
  double get widestLine => getMaxIntrinsicWidth(double.infinity);

  /// The width of the longest word.
  @internal
  double get widestWord {
    final tp = _painter(_w.size, 100000, _c.paper, null);
    final w = tp.minIntrinsicWidth;
    tp.dispose();
    return w;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);
  @override
  double computeMaxIntrinsicWidth(double height) {
    final tp = _painter(_w.size, 100000, _c.paper, null);
    final w = tp.width;
    tp.dispose();
    return w;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);
  @override
  double computeMaxIntrinsicHeight(double width) {
    final tp = _painter(
      _w.size,
      width.isFinite ? width : 100000,
      _c.paper,
      null,
    );
    final h = tp.height;
    tp.dispose();
    return h;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..label = _w.text
      ..textDirection = _dir;
  }

  /// Where the text is in a wider box, from 0 at the left to 1 at the right.
  double get _across => switch (_w.align) {
    TextAlign.left => 0,
    TextAlign.right => 1,
    TextAlign.center => .5,
    TextAlign.end => _dir == TextDirection.rtl ? 0 : 1,
    TextAlign.start || TextAlign.justify => _dir == TextDirection.rtl ? 1 : 0,
  };

  @override
  void paint(PaintingContext context, Offset offset) {
    // The run is placed whole, its hard print layers included: shifting each layer by the room its words alone leave
    // pushes the print past the box's end in right-to-left text.
    var lead = 0.0, reach = 0.0;
    for (final (p, at) in _layers) {
      if (at.dx < lead) lead = at.dx;
      if (at.dx + p.width > reach) reach = at.dx + p.width;
    }
    final room = size.width - (reach - lead);
    // At the start (0) nothing moves, as before; at the end the run's far edge meets the box's.
    final shift = room > 0 ? room * _across : 0.0;
    final canvas = context.canvas;
    final slant = _w.slant;
    if (slant != 0) {
      // Sheared about the box's foot, so the words keep their line.
      final foot = offset + Offset(0, size.height);
      canvas
        ..save()
        ..translate(foot.dx, foot.dy)
        ..skew(_dir == TextDirection.rtl ? slant : -slant, 0)
        ..translate(-foot.dx, -foot.dy);
    }
    final ground = _printGround;
    if (ground != null) {
      final paint = Paint()..color = ground;
      for (final line in _layers.last.$1.computeLineMetrics()) {
        final rect = Rect.fromLTWH(
          shift + line.left,
          line.baseline - line.ascent,
          line.width,
          line.ascent + line.descent,
        );
        context.canvas.drawRect(rect.inflate(1).shift(offset), paint);
      }
    }
    for (final (p, at) in _layers) {
      p.paint(canvas, offset + at + Offset(shift, 0));
    }
    if (slant != 0) canvas.restore();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }
}

/// A sound effect, such as "POW!", on a drawing.
///
/// `ComicColors.sfxOn` gives a colour that shows on the drawing's background.
///
/// ```dart
/// ComicSfx('Krash!', size: 32, fill: t.colors.sfxOn(2))
/// ```
class ComicSfx extends StatelessWidget {
  /// Creates a [ComicSfx].
  const ComicSfx(
    this.text, {
    super.key,
    this.size = 24,
    this.fill,
    this.tilt = 0,
    this.big = false,
  });

  /// The text.
  final String text;

  /// The font size.
  final double size;

  /// The colour; [ComicColors.caption] when null.
  final Color? fill;

  /// How far it is turned, in degrees; clockwise when positive.
  final double tilt;

  /// Whether it has the outline of a large sound effect.
  final bool big;
  @override
  Widget build(BuildContext context) {
    final c = ComicTheme.of(context).colors;
    final words = ComicLettering(
      text,
      size: size,
      fill: fill ?? c.caption,
      lineHeight: 1,
      tracking: .05,
      style: big ? ComicLetteringStyle.sfx : ComicLetteringStyle.pow,
    );
    return tilt == 0
        ? words
        : Transform.rotate(angle: tilt * math.pi / 180, child: words);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(DoubleProperty('size', size, defaultValue: 24))
      ..add(ColorProperty('fill', fill, defaultValue: null))
      ..add(DoubleProperty('tilt', tilt, defaultValue: 0))
      ..add(
        FlagProperty('big', value: big, ifTrue: 'big', defaultValue: false),
      );
  }
}
