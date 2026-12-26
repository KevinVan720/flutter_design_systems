import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// The one program that draws light: loading it, and building its pipeline
/// before anything needs it.
///
/// Only a piece that is lit draws with it; a grey one is a rounded box and a
/// hairline. Every state, the piece's opacity and its clip are numbers in the
/// program, so a backend builds one pipeline, and [warmUp] builds it before
/// the first frame, where a browser would otherwise build it on the first
/// touch.
///
/// `AuroraApp` and `AuroraHost` hold the web's first frame for it by
/// themselves. An app that hosts Northern Lights some other way calls
/// [warmUpNorthernLights] before `runApp`.
///
/// {@category Light}
abstract final class AuroraProgram {
  static ui.FragmentProgram? _program;
  static Future<ui.FragmentProgram?>? _loading;
  static Future<void>? _warming;
  static bool _warm = false;

  /// The shader asset.
  static const String asset =
      'packages/northern_lights_ui/shaders/northern_lights.frag';

  /// The program, loaded on the first call; null when the asset can't be
  /// loaded, and pieces then stay grey.
  static Future<ui.FragmentProgram?> load() {
    if (_program != null) return SynchronousFuture(_program);
    return _loading ??= ui.FragmentProgram.fromAsset(asset)
        // This package's own tests find it without the package's name.
        .catchError(
          (Object _) =>
              ui.FragmentProgram.fromAsset('shaders/northern_lights.frag'),
        )
        .then<ui.FragmentProgram?>((p) => _program = p)
        .catchError((Object _) {
          if (kIsWeb) _loading = null; // the next piece asks again
          return null;
        });
  }

  /// The loaded program, or null while (or if) it is unavailable.
  static ui.FragmentProgram? get programOrNull => _program;

  /// Whether [warmUp] has finished.
  static bool get isWarm => _warm;

  /// Loads the program and draws it once off screen, dark and light, so
  /// the backend builds its pipeline now. Completes normally when the asset
  /// is unavailable.
  static Future<void> warmUp() => _warming ??= _warmUp();

  static Future<void> _warmUp() async {
    final program = await load();
    if (program != null) {
      try {
        final shader = program.fragmentShader();
        final numbers = AuroraNumbers()
          ..box(8, 8, 7, 7)
          ..shape(4, 1, 1, light: false)
          ..fill(0.1, 0.1, 0.1, 1)
          ..edge(0.05, 0.5, 1.6, 0.5)
          ..touch(0, 0, 0.5, 34)
          ..ring(0, 0, 4, 0.5)
          ..head(0.5, 0.5, 1, below: true)
          ..hot(0, 4, 1, 3)
          ..hang(4, 5)
          ..fall(2, 1)
          ..clip(8, 8, 8, 8, 4)
          ..edges = 1
          ..rays = 1;
        numbers.values[AuroraNumbers.p + 2] = 4;
        numbers.values[AuroraNumbers.p + 3] = 9;
        numbers.values[AuroraNumbers.q + 3] = 1;
        numbers.values[AuroraNumbers.x + 1] = 4;
        numbers.values[AuroraNumbers.x + 2] = 9;
        numbers.values[AuroraNumbers.y + 3] = 1;
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        final paint = Paint()
          ..shader = shader
          ..isAntiAlias = false;
        numbers.write(shader);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        numbers
          ..shape(4, 1, 1, light: true)
          ..write(shader);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        final picture = recorder.endRecording();
        final image = picture.toImageSync(16, 16);
        await image.toByteData(); // Skwasm rasterises only what is read
        image.dispose();
        picture.dispose();
        shader.dispose();
      } catch (_) {
        // A backend that refuses the draw off screen builds the pipeline on
        // the first lit piece instead.
      }
    }
    _warm = true;
  }
}

/// Loads Northern Lights' program and builds its pipeline: call it once
/// before `runApp` when something other than `AuroraApp` or `AuroraHost`
/// (which hold the web's first frame for it) hosts the look.
///
/// {@category Light}
Future<void> warmUpNorthernLights() => AuroraProgram.warmUp();

/// Every number the program takes, in its order. All of them are written for
/// every draw, so none is left from the piece drawn before. Not exported.
class AuroraNumbers {
  /// The most patches an edge holds.
  static const int patches = 14;

  /// The most rays a flare has.
  static const int most = 9;

  /// Where the patches' and the rays' numbers begin.
  static const int p = 44,
      q = p + patches * 4,
      x = q + patches * 4,
      y = x + most * 4,
      count = y + most * 4;

  /// The numbers.
  final Float32List values = Float32List(count)..[40] = -1;

  /// How many patches and rays are set.
  int edges = 0, rays = 0;

  void _four(int at, double a, double b, double c, double d) {
    values[at] = a;
    values[at + 1] = b;
    values[at + 2] = c;
    values[at + 3] = d;
  }

  /// The piece's middle and half size.
  void box(double x, double y, double w, double h) => _four(0, x, y, w, h);

  /// Its corner radius, the device's pixels, its opacity, dark or light.
  void shape(
    double radius,
    double dpr,
    double opacity, {
    required bool light,
  }) => _four(4, radius, dpr, opacity, light ? 1 : 0);

  /// Its face, a negative [r] for none, and the amount of light.
  void fill(double r, double g, double b, double light) =>
      _four(8, r, g, b, light);

  /// Only its shadow, blurred by [sigma].
  void shadow(double sigma) => _four(8, -2, sigma, 0, 0);

  /// Its hairline, its focus line and how far its whole edge is open.
  void edge(double hairline, double line, double width, double open) =>
      _four(12, hairline, line, width, open);

  /// The opening under the pointer.
  void touch(double x, double y, double amount, double radius) =>
      _four(16, x, y, amount, radius);

  /// The opening a press sends out.
  void ring(double x, double y, double radius, double amount) =>
      _four(20, x, y, radius, amount);

  /// The opening that runs round a busy piece, and the flare's amount.
  void head(double place, double amount, double flare, {required bool below}) =>
      _four(24, place, amount, flare, below ? 1 : -1);

  /// The flare's bright middle, and how high a curtain's hem hangs.
  void hot(double x, double width, double white, double curtain) =>
      _four(28, x, width, white, curtain);

  /// The curtain's half width, and the moment its hem shows.
  void hang(double width, double time) {
    values[32] = width;
    values[33] = time;
  }

  /// The power light falls off by, and how high it rises: 1 as designed.
  void fall(double power, double rise) {
    values[34] = power;
    values[35] = rise;
  }

  /// The rounded box this piece lies in.
  void clip(double x, double y, double w, double h, double radius) {
    _four(36, x, y, w, h);
    values[40] = radius;
  }

  /// No box round it.
  void noClip() => values[40] = -1;

  /// Hands every number to [shader].
  void write(ui.FragmentShader shader) {
    // A strength of zero ends the list.
    if (edges < patches) values[q + edges * 4 + 3] = 0;
    if (rays < most) values[y + rays * 4 + 3] = 0;
    for (var i = 0; i < count; i++) {
      shader.setFloat(i, values[i]);
    }
  }
}

/// Whether the first frame is held for the warm-up: on the web, where a
/// program is compiled on its first draw. Not exported.
bool auroraHoldsFirstFrame = kIsWeb;

/// The longest the first frame waits. Not exported.
Duration auroraFirstFrameHoldLimit = const Duration(seconds: 3);

bool _held = false;

/// Holds the app's first frame until the program is built, once per isolate,
/// so the browser's own loading screen covers it. Not exported.
void auroraHoldFirstFrame() {
  if (!auroraHoldsFirstFrame || _held || AuroraProgram.isWarm) {
    AuroraProgram.load();
    return;
  }
  _held = true;
  final binding = RendererBinding.instance..deferFirstFrame();
  var holding = true;
  void allow() {
    if (!holding) return;
    holding = false;
    binding.allowFirstFrame();
  }

  final limit = Timer(auroraFirstFrameHoldLimit, allow);
  unawaited(
    AuroraProgram.warmUp().whenComplete(() {
      limit.cancel();
      allow();
      SchedulerBinding.instance.ensureVisualUpdate();
    }),
  );
}
