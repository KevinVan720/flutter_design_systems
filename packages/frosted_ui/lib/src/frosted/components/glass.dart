import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawGradient;

import '../materials.dart';
import '../merge.dart';
import '../parts/face.dart';
import '../parts/light_frame.dart';
import '../theme.dart';
import '../parts/styled.dart';

/// A surface of a [FrostedMaterial], with a [shape] or a [borderRadius].
///
/// On the page it blurs what is behind it. On another glass it is only a little
/// lighter. When all glass is opaque, it is too.
///
/// ```dart
/// FrostedSurface(material: FrostedMaterial.sheer, borderRadius: BorderRadius.circular(20), padding: const EdgeInsets.all(16), child: Text('Balance'))
/// ```
class FrostedSurface extends StatelessWidget {
  /// A surface of glass.
  const FrostedSurface({
    required this.material,
    this.borderRadius = BorderRadius.zero,
    this.shape,
    this.padding = EdgeInsets.zero,
    this.child,
    this.style,
    super.key,
  });

  /// What it is made of.
  final FrostedMaterial material;

  /// Its corners, unless it has a [shape].
  final BorderRadiusGeometry borderRadius;

  /// Its outline, instead of [borderRadius].
  final OutlinedBorder? shape;

  /// The space round [child].
  final EdgeInsetsGeometry padding;

  /// What is on it.
  final Widget? child;

  /// Its style, over [FrostedComponentThemes.surface], for its surface, its
  /// size, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.surface],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => FrostedGlass(
    material: material,
    radius: borderRadius.resolve(Directionality.maybeOf(context)),
    shape: shape,
    padding: padding.resolve(Directionality.maybeOf(context)),
    clipChild: true,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<FrostedMaterial>('material', material))
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>(
          'borderRadius',
          borderRadius,
          defaultValue: BorderRadius.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      );
  }
}

/// Draws a [backdrop], or the theme's when that is null. It takes no presses,
/// and a screen reader doesn't read it.
///
/// Below a [FrostedHost] every one of them draws its piece of one picture for
/// the whole app, so that there is no edge between two pages side by side.
///
/// ```dart
/// Positioned.fill(child: FrostedBackdropView())
/// ```
class FrostedBackdropView extends StatelessWidget {
  /// Draws a [backdrop].
  const FrostedBackdropView({this.backdrop, super.key});

  /// The backdrop; null uses the theme's.
  final FrostedBackdrop? backdrop;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final b = backdrop ?? t.backdrop;
    final Widget painted = switch (b.kind) {
      FrostedBackdropKind.dawn => FrostedAnchoredLight(
        painter: _LightBackdropPainter(
          ground: t.colorScheme.background,
          lights: t.lights,
          dark: t.isDark,
        ),
      ),
      FrostedBackdropKind.night => const FrostedAnchoredLight(
        painter: _NightBackdropPainter(),
      ),
      FrostedBackdropKind.image => FrostedAnchoredLight(
        decoration: BoxDecoration(
          color: t.colorScheme.background,
          image: DecorationImage(image: b.image!, fit: BoxFit.cover),
        ),
      ),
      FrostedBackdropKind.plain => ColoredBox(
        color: b.color ?? t.colorScheme.background,
      ),
      FrostedBackdropKind.decoration => FrostedAnchoredLight(
        decoration: b.decoration!,
      ),
    };
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(child: SizedBox.expand(child: painted)),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedBackdrop>(
        'backdrop',
        backdrop,
        defaultValue: null,
      ),
    );
  }
}

/// Gives text directly on a [backdrop] a colour that can be read there: light
/// text on the night sky or a dark picture in light mode, and dark text on a
/// light one in dark mode. Text on a surface keeps the theme's colour.
///
/// [FrostedScaffold] has it. Use it round what you put on a
/// [FrostedBackdropView] of your own.
///
/// A picture is measured after it is loaded; `FrostedBackdrop.image(picture,
/// brightness: Brightness.dark)` makes that unnecessary.
///
/// ```dart
/// Stack(children: [const Positioned.fill(child: FrostedBackdropView()), FrostedPageForeground(child: Center(child: Text('Recent')))])
/// ```
class FrostedPageForeground extends StatefulWidget {
  /// Gives the text in [child] a colour for the [backdrop].
  const FrostedPageForeground({this.backdrop, required this.child, super.key});

  /// The backdrop; null uses the theme's.
  final FrostedBackdrop? backdrop;

  /// What is on it.
  final Widget child;

  /// How much easier to read the other text colour has to be before it is used,
  /// so that a picture both light and dark keeps the theme's.
  static const double clearly = 1.25;

  @override
  State<FrostedPageForeground> createState() => _FrostedPageForegroundState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedBackdrop>(
        'backdrop',
        backdrop,
        defaultValue: null,
      ),
    );
  }
}

class _FrostedPageForegroundState extends State<FrostedPageForeground> {
  // Each picture as measured: its colours at 16 by 16, straight RGBA. A few
  // at most; pages over one backdrop share its measure.
  static final Map<ImageProvider, Uint8List> _measured = {};
  static const int _side = 16;

  ImageProvider? _picture;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  static ImageProvider? _pictureOf(FrostedBackdrop b) => b.brightness != null
      ? null
      : switch (b.kind) {
          FrostedBackdropKind.image => b.image,
          FrostedBackdropKind.decoration => switch (b.decoration) {
            BoxDecoration(image: final DecorationImage picture) =>
              picture.image,
            _ => null,
          },
          _ => null,
        };

  void _watch(ImageProvider? picture) {
    if (picture == _picture) return;
    _stop();
    _picture = picture;
    if (picture == null || _measured.containsKey(picture)) return;
    late final ImageStreamListener listener;
    listener = ImageStreamListener((info, _) {
      if (!identical(_listener, listener)) {
        info.dispose();
        return;
      }
      _stop();
      _measure(picture, info);
    }, onError: (_, _) => _stop());
    _listener = listener;
    _stream = picture.resolve(createLocalImageConfiguration(context))
      ..addListener(listener);
  }

  void _stop() {
    final (stream, listener) = (_stream, _listener);
    _stream = null;
    _listener = null;
    if (stream != null && listener != null) stream.removeListener(listener);
  }

  Future<void> _measure(ImageProvider picture, ImageInfo info) async {
    try {
      final image = info.image;
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & const Size.square(_side + .0),
        Paint()..filterQuality = FilterQuality.medium,
      );
      final drawn = recorder.endRecording();
      final small = drawn.toImageSync(_side, _side);
      drawn.dispose();
      final bytes = await small.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      small.dispose();
      if (bytes == null) return;
      if (_measured.length >= 8) _measured.remove(_measured.keys.first);
      _measured[picture] = bytes.buffer.asUint8List();
    } finally {
      info.dispose();
    }
    if (mounted && _picture == picture) setState(() {});
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  /// How light the backdrop is over this [background]: the geometric mean of
  /// the luminance of its colours. Null when it isn't known.
  static double? _toneOf(FrostedBackdrop b, Color background) {
    double over(Color c) => Color.alphaBlend(c, background).computeLuminance();
    double mean(Iterable<double> tones) {
      var (sum, n) = (0.0, 0);
      for (final l in tones) {
        sum += math.log(l + .05);
        n++;
      }
      return n == 0 ? double.nan : math.exp(sum / n) - .05;
    }

    final picture = _pictureOf(b);
    final pixels = picture == null ? null : _measured[picture];
    if (pixels != null) {
      final under = switch (b.decoration) {
        BoxDecoration(:final color?) => Color.alphaBlend(color, background),
        _ => background,
      };
      return mean([
        for (var i = 0; i + 3 < pixels.length; i += 4)
          Color.alphaBlend(
            Color.fromARGB(
              pixels[i + 3],
              pixels[i],
              pixels[i + 1],
              pixels[i + 2],
            ),
            under,
          ).computeLuminance(),
      ]);
    }
    if (picture != null) return null;
    final colours = switch (b.decoration) {
      BoxDecoration(:final color, :final gradient) => [
        ?color,
        ...?gradient?.colors,
      ],
      ShapeDecoration(:final color, :final gradient) => [
        ?color,
        ...?gradient?.colors,
      ],
      _ => const <Color>[],
    };
    final tone = mean(colours.map(over));
    return tone.isNaN ? null : tone;
  }

  /// The colour in the middle of the night sky.
  static const Color _night = Color(0xFF26407E);

  /// The colour of [b] behind text: its own, the middle of the night sky, or a
  /// grey as light as what was measured.
  static Color _groundOf(FrostedBackdrop b, Color ground) {
    if (b.kind == FrostedBackdropKind.night) return _night;
    if (b.kind == FrostedBackdropKind.plain) {
      return Color.alphaBlend(b.color ?? ground, ground);
    }
    final tone =
        _toneOf(b, ground) ??
        switch (b.brightness) {
          Brightness.dark => _night.computeLuminance(),
          _ => ground.computeLuminance(),
        };
    final v = tone <= .0031308
        ? 12.92 * tone
        : 1.055 * math.pow(tone, 1 / 2.4) - .055;
    return Color.from(alpha: 1, red: v, green: v, blue: v);
  }

  /// Whether text directly on [b] uses the text colour of [other] instead of
  /// that of [base].
  static bool _takesOther(
    FrostedThemeData base,
    FrostedThemeData other,
    FrostedBackdrop b,
  ) {
    if (other.isDark == base.isDark) return false;
    final given =
        b.brightness ??
        (b.kind == FrostedBackdropKind.night ? Brightness.dark : null);
    if (given != null) return given != base.brightness;
    final ground = base.colorScheme.background;
    final tone = switch (b.kind) {
      FrostedBackdropKind.dawn || FrostedBackdropKind.night => null,
      FrostedBackdropKind.plain => Color.alphaBlend(
        b.color ?? ground,
        ground,
      ).computeLuminance(),
      FrostedBackdropKind.image ||
      FrostedBackdropKind.decoration => _toneOf(b, ground),
    };
    if (tone == null) return false;
    double reads(Color ink) {
      final l = ink.computeLuminance();
      return (math.max(l, tone) + .05) / (math.min(l, tone) + .05);
    }

    return reads(other.colorScheme.textPrimary) >=
        FrostedPageForeground.clearly * reads(base.colorScheme.textPrimary);
  }

  @override
  Widget build(BuildContext context) {
    final base = FrostedTheme.of(context);
    final backdrop = widget.backdrop ?? base.backdrop;
    _watch(_pictureOf(backdrop));
    var other = base.isDark
        ? FrostedTheme.lightOf(context)
        : FrostedTheme.darkOf(context);
    // An app may name one theme for both appearances.
    if (other.isDark == base.isDark) {
      other = base.isDark ? base.lightTwin : base.darkTwin;
    }
    if (_takesOther(base, other, backdrop)) {
      return FrostedPageForegroundScope.pageOf(
        context,
        base: base,
        other: other,
        background: _groundOf(backdrop, base.colorScheme.background),
        child: widget.child,
      );
    }
    // A page over the theme's own backdrop inside one over another keeps the
    // theme's ink.
    return FrostedPageForegroundScope.maybeOf(context) == null
        ? widget.child
        : FrostedPageForegroundScope.own(base: base, child: widget.child);
  }
}

/// Draws the page's colour and three large soft patches: at the top start, in
/// the middle at the end, and at the bottom start.
class _LightBackdropPainter extends FrostedWashPainter {
  const _LightBackdropPainter({
    required this.ground,
    required this.lights,
    required this.dark,
  });

  final Color ground;
  final FrostedLights lights;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = ground);
    final span = math.max(size.width, math.min(size.height, 900.0));
    // The shares and the boost are the ones the theme holds its inks to
    // (FrostedLights.peaksOver), so no word stands on a deeper wash than it
    // was made to read on.
    const shares = FrostedLights.backdropShares;
    final glows = <(Offset, double, Color, double)>[
      (
        Offset(size.width * .08, size.height * .06),
        .62,
        lights.lilac,
        shares[0],
      ),
      (
        Offset(size.width * .92, size.height * .34),
        .56,
        lights.rose,
        shares[1],
      ),
      (
        Offset(size.width * .22, size.height * .78),
        .60,
        lights.peach,
        shares[2],
      ),
      (Offset(size.width * .86, size.height * .96), .42, lights.lilac, .6),
    ];
    final strength = lights.strength * FrostedLights.backdropBoost(dark: dark);
    for (final (centre, reach, colour, share) in glows) {
      final r = span * reach;
      final alpha = math.min(1.0, colour.a * share * strength);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RawGradient.radial(
            centre,
            r,
            [
              colour.withValues(alpha: alpha),
              colour.withValues(alpha: alpha * .45),
              colour.withValues(alpha: 0),
            ],
            const [0, .45, 1],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_LightBackdropPainter old) =>
      old.ground != ground || old.lights != lights || old.dark != dark;
}

/// Draws the night sky: deep blue to violet, with a green and a violet light
/// near the bottom, and stars.
class _NightBackdropPainter extends FrostedWashPainter {
  const _NightBackdropPainter();

  /// The height at the top where the title and the top bar are, without stars.
  static const double _titleBand = 132;

  /// The height over which the stars appear below that.
  static const double _titleFade = 48;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RawGradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          const [Color(0xFF070A1C), Color(0xFF111338), Color(0xFF24154A)],
          const [0, .55, 1],
        ),
    );
    final span = math.max(size.width, math.min(size.height, 900.0));
    final glows = <(Offset, double, Color)>[
      (
        Offset(size.width * .18, size.height * .30),
        .70,
        const Color(0x8C1FC7A6),
      ),
      (
        Offset(size.width * .78, size.height * .18),
        .55,
        const Color(0x7A3B82F6),
      ),
      (
        Offset(size.width * .70, size.height * .82),
        .75,
        const Color(0x99A855F7),
      ),
      (
        Offset(size.width * .12, size.height * .92),
        .45,
        const Color(0x66EC4899),
      ),
    ];
    for (final (centre, reach, colour) in glows) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RawGradient.radial(
            centre,
            span * reach,
            [
              colour,
              colour.withValues(alpha: colour.a * .35),
              colour.withValues(alpha: 0),
            ],
            const [0, .5, 1],
          ),
      );
    }
  }

  @override
  void paintDetail(Canvas canvas, Size size) {
    // Stars: the same scatter at every size, one per 6,000 square points,
    // none in the band a page's title stands in (a star by a word reads as
    // a stray mark), coming in under it.
    final random = math.Random(7);
    final count = (size.width * size.height / 6000).clamp(24, 260).round();
    final star = Paint();
    for (var i = 0; i < count; i++) {
      final p = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final bright = random.nextDouble();
      final clear = ((p.dy - _titleBand) / _titleFade).clamp(0.0, 1.0);
      if (clear == 0) continue;
      star.color = const Color(0xFFFFFFFF)
          .withValues(alpha: (.25 + .55 * bright * bright) * clear);
      canvas.drawCircle(p, .6 + bright * .9, star);
    }
  }

  @override
  bool shouldRepaint(_NightBackdropPainter old) => false;
}

/// Says that the widgets below are on glass, so that a glass surface there
/// isn't blurred a second time. With [on] false they are on the page again, as
/// a panel that opens from a card.
///
/// Every surface of Frosted has one. Use it round what you put on a glass
/// surface of your own. What the components do on it is their [FrostedMerge].
///
/// ```dart
/// FrostedOnGlass(
///   material: FrostedMaterial.sheer,
///   child: FrostedButton(onPressed: () {}, child: const Text('Share')),
/// )
/// ```
///
/// {@category Theme}
class FrostedOnGlass extends InheritedWidget {
  /// Says that [child] is on glass.
  const FrostedOnGlass({
    required super.child,
    this.on = true,
    this.material,
    super.key,
  });

  /// Whether the widgets below are on glass.
  final bool on;

  /// The glass they are on; null for none, or when it isn't known.
  final FrostedMaterial? material;

  /// Whether [context] is on glass.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FrostedOnGlass>()?.on ?? false;

  /// The nearest one above [context], or null on the page.
  static FrostedOnGlass? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedOnGlass>();

  @override
  bool updateShouldNotify(FrostedOnGlass oldWidget) =>
      oldWidget.on != on || oldWidget.material != material;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('on', value: on, ifFalse: 'off the glass', showName: true),
      )
      ..add(
        EnumProperty<FrostedMaterial>('material', material, defaultValue: null),
      );
  }
}

/// Whether glass is opaque at [context]: the theme asks for it
/// ([FrostedThemeData.opaqueMaterials]), or the platform for high contrast.
bool frostedOpaqueAt(BuildContext context) =>
    context.frostedTheme.opaqueMaterials ||
    (MediaQuery.maybeHighContrastOf(context) ?? false);
