import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

import 'programs.dart';

/// Gradients that a browser compiles in no time.
///
/// Skia dithers its gradients with a small picture. A shader that reads a picture takes an iPhone's browser a fifth of a second to compile, one
/// that reads none a hundredth, and a page has a dozen of them: one for each way a gradient is cut and edged. These work the dithering out.
/// Outside a browser, and until the shader has loaded, they are Flutter's own.
abstract final class Ramp {
  static const _most = 16;

  /// Whether they are made here. A test may say so.
  static var own = kIsWeb;

  static ui.FragmentProgram? _program;
  static Future<void>? _coming;

  /// Whether the shader is there.
  static bool get ready => own && _program != null;

  /// Loads the shader, once.
  static Future<void> load() async {
    if (own) await (_coming ??= _load());
  }

  static Future<void> _load() async {
    final asset = '${GlassPrograms.folder}/ramp.frag';
    try {
      // First the file, as for the glass: the engine never asks again for one that failed.
      if (kIsWeb) await rootBundle.load(asset);
      _program = await ui.FragmentProgram.fromAsset(asset);
    } catch (_) {
      // Flutter's own will do until it is asked for again.
      _coming = null;
    }
  }

  /// From [from] to [to].
  static ui.Shader linear(
    Offset from,
    Offset to,
    List<Color> colors, [
    List<double>? stops,
  ]) {
    final way = to - from, far = way.distanceSquared;
    return (far == 0
            ? null
            : _made(false, colors, stops, [
                from.dx,
                from.dy,
                way.dx / far,
                way.dy / far,
              ])) ??
        ui.Gradient.linear(from, to, colors, stops ?? _evenly(colors));
  }

  /// Out from [middle] as far as [radius].
  static ui.Shader radial(
    Offset middle,
    double radius,
    List<Color> colors, [
    List<double>? stops,
  ]) =>
      (radius <= 0
          ? null
          : _made(true, colors, stops, [
              middle.dx,
              middle.dy,
              1 / radius,
              0,
            ])) ??
      ui.Gradient.radial(middle, radius, colors, stops ?? _evenly(colors));

  // Flutter's own asks for the stops of more than two colours.
  static List<double>? _evenly(List<Color> colors) => colors.length < 3
      ? null
      : [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];

  static ui.Shader? _made(
    bool round,
    List<Color> colors,
    List<double>? stops,
    List<double> way,
  ) {
    final program = own ? _program : null, many = colors.length;
    if (program == null || many > _most || many < 2) return null;
    final shader = program.fragmentShader();
    var i = 0;
    void put(double v) => shader.setFloat(i++, v);
    way.forEach(put);
    put(round ? 1 : 0);
    put(many.toDouble());
    put(
      WidgetsBinding
              .instance
              .platformDispatcher
              .implicitView
              ?.devicePixelRatio ??
          1,
    );
    put(0);
    for (var k = 0; k < _most; k++) {
      put(k >= many ? 1 : stops?[k] ?? k / (many - 1));
    }
    for (final c in colors) {
      put(c.r);
      put(c.g);
      put(c.b);
      put(c.a);
    }
    return shader;
  }
}

/// A [LinearGradient] that is drawn as a [Ramp].
class RampGradient extends LinearGradient {
  /// From [begin] to [end].
  const RampGradient({
    super.begin,
    super.end,
    required super.colors,
    super.stops,
  });

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) =>
      Ramp.ready
      ? Ramp.linear(
          begin.resolve(textDirection).withinRect(rect),
          end.resolve(textDirection).withinRect(rect),
          colors,
          stops,
        )
      : super.createShader(rect, textDirection: textDirection);

  // What it turns into on the way to another one is drawn the same way.
  @override
  RampGradient scale(double factor) => _alike(super.scale(factor));

  @override
  RampGradient withOpacity(double opacity) =>
      _alike(super.withOpacity(opacity));

  @override
  Gradient? lerpFrom(Gradient? a, double t) => _between(super.lerpFrom(a, t));

  @override
  Gradient? lerpTo(Gradient? b, double t) => _between(super.lerpTo(b, t));

  static Gradient? _between(Gradient? of) =>
      of is LinearGradient &&
          of.tileMode == TileMode.clamp &&
          of.transform == null
      ? _alike(of)
      : of;

  static RampGradient _alike(LinearGradient of) => RampGradient(
    begin: of.begin,
    end: of.end,
    colors: of.colors,
    stops: of.stops,
  );
}
