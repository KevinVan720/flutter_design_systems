/// Gradients that a browser draws sooner than Flutter's.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gradients for a painter that a browser draws much sooner than [ui.Gradient]. They look the same.
///
/// The first time a browser draws a gradient, it compiles a shader for that combination of colors, shape and clip, and
/// the page stands still meanwhile: up to 0.2 s for each on a phone. These share one shader for each shape and clip, and
/// it compiles much faster. In a decoration, use [RawLinearGradient], [RawRadialGradient] and [RawSweepGradient].
///
/// Put a [RawGradientHost] around the app. Without one, and everywhere except in a browser, these are Flutter's own
/// gradients. So is a gradient with more than twelve colors, with [TileMode.decal], with a focal point outside its
/// circle, or without a length.
///
/// **Don't change a gradient on every frame.** A browser keeps each different gradient, about 300 bytes, until the page
/// is closed. Move or rotate the canvas instead, or round the animation to a few hundred steps. Scrolling needs nothing:
/// positions are rounded to a quarter of a pixel.
///
/// ```dart
/// final box = Offset.zero & size;
/// canvas.drawRect(
///   box,
///   Paint()
///     ..shader = RawGradient.linear(box.topCenter, box.bottomCenter, const [
///       Color(0xFFF7F2E8),
///       Color(0xFFE2D8C4),
///     ]),
/// );
/// ```
///
/// {@category Shapes & painting}
abstract final class RawGradient {
  /// A linear gradient, with the arguments of [ui.Gradient.linear].
  static ui.Shader linear(
    Offset from,
    Offset to,
    List<Color> colors, [
    List<double>? colorStops,
    TileMode tileMode = TileMode.clamp,
    Float64List? matrix4,
  ]) {
    final way = to - from, long = way.distanceSquared, length = way.distance;
    // Where a line at right angles through the origin meets it: a gradient that moves
    // sideways stays the same one.
    final along = long == 0
        ? 0.0
        : _rounded((from.dx * way.dx + from.dy * way.dy) / length, length);
    final start = long == 0 ? from : way * (along / length);
    return (long == 0
            ? null
            : _GradientProgram.shader(
                colors,
                colorStops,
                tileMode,
                matrix4,
                0,
                [start.dx, start.dy, way.dx / long, way.dy / long],
              )) ??
        ui.Gradient.linear(from, to, colors, colorStops, tileMode, matrix4);
  }

  /// A radial gradient, with the arguments of [ui.Gradient.radial].
  static ui.Shader radial(
    Offset center,
    double radius,
    List<Color> colors, [
    List<double>? colorStops,
    TileMode tileMode = TileMode.clamp,
    Float64List? matrix4,
    Offset? focal,
    double focalRadius = 0,
  ]) {
    final off = radius > 0
        ? ((focal ?? center) - center) / radius
        : Offset.zero;
    final inside = radius > 0 && focalRadius == 0 && off.distance < 0.999;
    return (inside
            ? _GradientProgram.shader(
                colors,
                colorStops,
                tileMode,
                matrix4,
                1,
                [
                  _rounded(center.dx, radius),
                  _rounded(center.dy, radius),
                  1 / radius,
                  0,
                  off.dx,
                  off.dy,
                ],
              )
            : null) ??
        ui.Gradient.radial(
          center,
          radius,
          colors,
          colorStops,
          tileMode,
          matrix4,
          focal,
          focalRadius,
        );
  }

  /// A sweep gradient, with the arguments of [ui.Gradient.sweep].
  static ui.Shader sweep(
    Offset center,
    List<Color> colors, [
    List<double>? colorStops,
    TileMode tileMode = TileMode.clamp,
    double startAngle = 0,
    double endAngle = math.pi * 2,
    Float64List? matrix4,
  ]) =>
      _GradientProgram.shader(colors, colorStops, tileMode, matrix4, 2, [
        _rounded(center.dx, 16),
        _rounded(center.dy, 16),
        startAngle,
        1 / math.max(endAngle - startAngle, 1e-9),
      ]) ??
      ui.Gradient.sweep(
        center,
        colors,
        colorStops,
        tileMode,
        startAngle,
        endAngle,
        matrix4,
      );

  // Rounds a position to a quarter of a pixel, or less for a gradient under 64
  // pixels [long]: with two colours that is less than half a level of 255. A page
  // that is painted again as it scrolls has a limited number of gradients then.
  static double _rounded(double position, double long) {
    var step = 0.25;
    while (step * 255 > long && step > 1e-6) {
      step /= 2;
    }
    return (position / step).roundToDouble() * step;
  }

  /// Uses [program] from now on, or Flutter's own gradients when null.
  @visibleForTesting
  static void debugUse(ui.FragmentProgram? program) {
    _GradientProgram.program = program;
    _GradientProgram._shaders.clear();
  }

  /// The number of different gradients made since [debugUse].
  @visibleForTesting
  static int get debugCount => _GradientProgram._shaders.length;

  // The stops Flutter's gradients have where they name none.
  static List<double> _stops(Gradient gradient) =>
      gradient.stops ??
      [
        for (var i = 0; i < gradient.colors.length; i++)
          i / (gradient.colors.length - 1),
      ];

  static Float64List? _matrix(
    Gradient gradient,
    Rect rect,
    TextDirection? textDirection,
  ) => gradient.transform
      ?.transform(rect, textDirection: textDirection)
      ?.storage;
}

/// A [LinearGradient] that a browser draws much sooner. It needs a [RawGradientHost], as every [RawGradient] does.
///
/// ```dart
/// const DecoratedBox(
///   decoration: BoxDecoration(
///     gradient: RawLinearGradient(
///       begin: Alignment.topCenter,
///       end: Alignment.bottomCenter,
///       colors: [Color(0xFFF7F2E8), Color(0xFFE2D8C4)],
///     ),
///   ),
///   child: SizedBox(width: 120, height: 48),
/// )
/// ```
///
/// {@category Shapes & painting}
class RawLinearGradient extends LinearGradient {
  /// Creates a linear gradient, with the arguments of [LinearGradient.new].
  const RawLinearGradient({
    super.begin,
    super.end,
    required super.colors,
    super.stops,
    super.tileMode,
    super.transform,
  });

  static LinearGradient? _of(Gradient? gradient) => switch (gradient) {
    null || RawLinearGradient() => gradient as LinearGradient?,
    LinearGradient(
      :final begin,
      :final end,
      :final colors,
      :final stops,
      :final tileMode,
      :final transform,
    ) =>
      RawLinearGradient(
        begin: begin,
        end: end,
        colors: colors,
        stops: stops,
        tileMode: tileMode,
        transform: transform,
      ),
    _ => null,
  };

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) =>
      RawGradient.linear(
        begin.resolve(textDirection).withinRect(rect),
        end.resolve(textDirection).withinRect(rect),
        colors,
        RawGradient._stops(this),
        tileMode,
        RawGradient._matrix(this, rect, textDirection),
      );

  @override
  LinearGradient scale(double factor) => _of(super.scale(factor))!;

  @override
  LinearGradient withOpacity(double opacity) =>
      _of(super.withOpacity(opacity))!;

  @override
  Gradient? lerpFrom(Gradient? a, double t) {
    final between = super.lerpFrom(a, t);
    return _of(between) ?? between;
  }

  @override
  Gradient? lerpTo(Gradient? b, double t) {
    final between = super.lerpTo(b, t);
    return _of(between) ?? between;
  }
}

/// A [RadialGradient] that a browser draws much sooner. It needs a [RawGradientHost], as every [RawGradient] does.
///
/// ```dart
/// const DecoratedBox(
///   decoration: BoxDecoration(
///     shape: BoxShape.circle,
///     gradient: RawRadialGradient(
///       center: Alignment(-0.3, -0.4),
///       colors: [Color(0xFFFFB4A8), Color(0xFFFF4A33)],
///     ),
///   ),
///   child: SizedBox.square(dimension: 16),
/// )
/// ```
///
/// {@category Shapes & painting}
class RawRadialGradient extends RadialGradient {
  /// Creates a radial gradient, with the arguments of [RadialGradient.new].
  const RawRadialGradient({
    super.center,
    super.radius,
    required super.colors,
    super.stops,
    super.tileMode,
    super.focal,
    super.focalRadius,
    super.transform,
  });

  static RadialGradient? _of(Gradient? gradient) => switch (gradient) {
    null || RawRadialGradient() => gradient as RadialGradient?,
    RadialGradient(
      :final center,
      :final radius,
      :final colors,
      :final stops,
      :final tileMode,
      :final focal,
      :final focalRadius,
      :final transform,
    ) =>
      RawRadialGradient(
        center: center,
        radius: radius,
        colors: colors,
        stops: stops,
        tileMode: tileMode,
        focal: focal,
        focalRadius: focalRadius,
        transform: transform,
      ),
    _ => null,
  };

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) =>
      RawGradient.radial(
        center.resolve(textDirection).withinRect(rect),
        radius * rect.shortestSide,
        colors,
        RawGradient._stops(this),
        tileMode,
        RawGradient._matrix(this, rect, textDirection),
        focal?.resolve(textDirection).withinRect(rect),
        focalRadius * rect.shortestSide,
      );

  @override
  RadialGradient scale(double factor) => _of(super.scale(factor))!;

  @override
  RadialGradient withOpacity(double opacity) =>
      _of(super.withOpacity(opacity))!;

  @override
  Gradient? lerpFrom(Gradient? a, double t) {
    final between = super.lerpFrom(a, t);
    return _of(between) ?? between;
  }

  @override
  Gradient? lerpTo(Gradient? b, double t) {
    final between = super.lerpTo(b, t);
    return _of(between) ?? between;
  }
}

/// A [SweepGradient] that a browser draws much sooner. It needs a [RawGradientHost], as every [RawGradient] does.
///
/// ```dart
/// const DecoratedBox(
///   decoration: BoxDecoration(
///     shape: BoxShape.circle,
///     gradient: RawSweepGradient(
///       colors: [Color(0xFFE8ECF0), Color(0xFF8A94A0), Color(0xFFE8ECF0)],
///     ),
///   ),
///   child: SizedBox.square(dimension: 40),
/// )
/// ```
///
/// {@category Shapes & painting}
class RawSweepGradient extends SweepGradient {
  /// Creates a sweep gradient, with the arguments of [SweepGradient.new].
  const RawSweepGradient({
    super.center,
    super.startAngle,
    super.endAngle,
    required super.colors,
    super.stops,
    super.tileMode,
    super.transform,
  });

  static SweepGradient? _of(Gradient? gradient) => switch (gradient) {
    null || RawSweepGradient() => gradient as SweepGradient?,
    SweepGradient(
      :final center,
      :final startAngle,
      :final endAngle,
      :final colors,
      :final stops,
      :final tileMode,
      :final transform,
    ) =>
      RawSweepGradient(
        center: center,
        startAngle: startAngle,
        endAngle: endAngle,
        colors: colors,
        stops: stops,
        tileMode: tileMode,
        transform: transform,
      ),
    _ => null,
  };

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) =>
      RawGradient.sweep(
        center.resolve(textDirection).withinRect(rect),
        colors,
        RawGradient._stops(this),
        tileMode,
        startAngle,
        endAngle,
        RawGradient._matrix(this, rect, textDirection),
      );

  @override
  SweepGradient scale(double factor) => _of(super.scale(factor))!;

  @override
  SweepGradient withOpacity(double opacity) => _of(super.withOpacity(opacity))!;

  @override
  Gradient? lerpFrom(Gradient? a, double t) {
    final between = super.lerpFrom(a, t);
    return _of(between) ?? between;
  }

  @override
  Gradient? lerpTo(Gradient? b, double t) {
    final between = super.lerpTo(b, t);
    return _of(between) ?? between;
  }
}

/// Loads the shader of [RawGradient] in a browser. Put it around the app.
///
/// Until the shader is there, for three seconds at most, the app's first frame waits, so the page's own loading screen
/// stays. The app of a design system on ui_core may have one already. Outside a browser it does nothing.
///
/// ```dart
/// const RawGradientHost(child: Text('Today'))
/// ```
///
/// {@category Shapes & painting}
class RawGradientHost extends StatefulWidget {
  /// Creates a host that shows [child] once the shader is loaded.
  const RawGradientHost({super.key, required this.child});

  /// The app.
  final Widget child;

  @override
  State<RawGradientHost> createState() => _RawGradientHostState();
}

class _RawGradientHostState extends State<RawGradientHost> {
  // Whether the app had to wait: then it keeps its place in the tree as it shows.
  final bool _waits = !_GradientProgram.isSettled;
  late bool _shows = !_waits;

  @override
  void initState() {
    super.initState();
    if (_waits) unawaited(_wait());
  }

  Future<void> _wait() async {
    final binding = RendererBinding.instance..deferFirstFrame();
    await _GradientProgram.load();
    binding.allowFirstFrame();
    if (mounted) setState(() => _shows = true);
  }

  @override
  Widget build(BuildContext context) => _waits
      ? Visibility.maintain(visible: _shows, child: widget.child)
      : widget.child;
}

abstract final class _GradientProgram {
  static ui.FragmentProgram? program;

  // Whether it is loaded, or won't be.
  static bool isSettled = !kIsWeb;
  static Future<void>? _loading;

  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      program = await ui.FragmentProgram.fromAsset(
        'packages/ui_core/shaders/gradient.frag',
      ).timeout(const Duration(seconds: 3));
    } catch (_) {
      // Flutter's own gradients look the same.
    }
    isSettled = true;
  }

  // One for each gradient there has been. The web reads a shader's numbers whenever it
  // shows what was drawn with it, and doesn't free them by itself: they can't be
  // changed or let go of while a picture may still have them, and nothing here can
  // tell when that ends.
  static final Map<_Numbers, ui.FragmentShader> _shaders = {};

  // The most colours; four vectors to lay it out, a stop and four numbers for each.
  static const int _colors = 12, _count = 16 + 5 * _colors;

  // The shader of a gradient of [kind], laid out by [measures], or null where it has
  // to be Flutter's.
  static ui.Shader? shader(
    List<Color> colors,
    List<double>? stops,
    TileMode tileMode,
    Float64List? matrix,
    double kind,
    List<double> measures,
  ) {
    final n = colors.length;
    if (program == null ||
        n > _colors ||
        tileMode == TileMode.decal ||
        colors.any((color) => color.colorSpace != ui.ColorSpace.sRGB)) {
      return null;
    }
    // From the shape's space back to the gradient's own.
    var back = Matrix4.identity();
    if (matrix != null) {
      back = Matrix4.fromFloat64List(Float64List.fromList(matrix));
      if (back.invert() == 0) return null;
    }
    final m = back.storage;
    final ratio =
        ui.PlatformDispatcher.instance.views.firstOrNull?.devicePixelRatio ?? 1;
    final numbers = Float32List(_count)
      ..setAll(0, [m[0], m[1], m[4], m[5], m[12], m[13], kind, ratio])
      ..setAll(8, measures)
      ..[14] = switch (tileMode) {
        TileMode.repeated => 1,
        TileMode.mirror => 2,
        _ => 0,
      };
    for (var k = 0; k < _colors; k++) {
      numbers[16 + k] = k >= n ? 1 : stops?[k] ?? (n == 1 ? 0 : k / (n - 1));
      final Color(:r, :g, :b, :a) = colors[math.min(k, n - 1)];
      numbers.setAll(16 + _colors + 4 * k, [r, g, b, a]);
    }
    return _shaders[_Numbers(numbers)] ??= _made(numbers);
  }

  static ui.FragmentShader _made(Float32List numbers) {
    final shader = program!.fragmentShader();
    for (var i = 0; i < _count; i++) {
      shader.setFloat(i, numbers[i]);
    }
    return shader;
  }
}

@immutable
class _Numbers {
  _Numbers(this.all) : hashCode = Object.hashAll(all);

  final Float32List all;

  @override
  final int hashCode;

  @override
  bool operator ==(Object other) =>
      other is _Numbers &&
      other.hashCode == hashCode &&
      listEquals(other.all, all);
}
