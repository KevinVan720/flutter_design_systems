import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// The one program that draws light: loading it, and building its pipeline
/// before anything needs it.
///
/// Only a piece that is lit draws with it; a dark one is a rounded box. Every
/// state, the piece's opacity and the edges its light ends at are numbers in the
/// program, so a backend builds one pipeline, and [warmUp] builds it before
/// the first frame, where a browser would otherwise build it on the first
/// touch.
///
/// `BacklitApp` and `BacklitHost` hold the web's first frame for it by
/// themselves. An app that hosts Backlit some other way calls
/// [warmUpBacklit] before `runApp`.
///
/// {@category Light}
abstract final class BacklitProgram {
  static ui.FragmentProgram? _program;
  static Future<ui.FragmentProgram?>? _loading;
  static Future<void>? _warming;
  static bool _warm = false;

  /// The shader asset.
  static const String asset = 'packages/backlit_ui/shaders/backlit.frag';

  /// The program, loaded on the first call; null when the asset can't be
  /// loaded, and pieces then stay dark.
  static Future<ui.FragmentProgram?> load() {
    if (_program != null) return SynchronousFuture(_program);
    return _loading ??= ui.FragmentProgram.fromAsset(asset)
        // This package's own tests find it without the package's name.
        .catchError(
          (Object _) => ui.FragmentProgram.fromAsset('shaders/backlit.frag'),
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

  /// Loads the program and draws it once off screen, outside and inside, so
  /// the backend builds its pipeline now. Completes normally when the asset
  /// is unavailable.
  static Future<void> warmUp() => _warming ??= _warmUp();

  static Future<void> _warmUp() async {
    final program = await load();
    if (program != null) {
      try {
        final shader = program.fragmentShader();
        final numbers = BacklitNumbers()
          ..box(8, 8, 4, 4)
          ..shape(4, 1, 1, inside: false)
          ..wall(0.1, 0.1, 0.1, pale: false)
          ..glow(0.5, 4, 8, 1)
          ..touch(0, 0, 0.5, 34)
          ..run(0.5, 0.5, 1, rtl: false)
          ..lamps(const [1, 0.6, 0.3, 0.4, 0.6, 1], 1, 1)
          ..level(1, 0.5, 1, upward: false)
          ..outline(8, 8, 8, 8, 4, 4);
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        final paint = Paint()
          ..shader = shader
          ..isAntiAlias = false;
        numbers.write(shader);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        numbers
          ..shape(4, 1, 1, inside: true)
          ..wall(0.9, 0.9, 0.9, pale: true)
          ..write(shader);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 16, 16), paint);
        final picture = recorder.endRecording();
        final image = picture.toImageSync(16, 16);
        picture.dispose();
        // Skwasm rasterises only what is read. The image goes as soon as it is,
        // in a widget test too, whose clock may stand still.
        await Zone.root.run(
          () => image.toByteData().whenComplete(image.dispose),
        );
        shader.dispose();
      } catch (_) {
        // A backend that refuses the draw off screen builds the pipeline on
        // the first lit piece instead.
      }
    }
    _warm = true;
  }
}

/// Loads Backlit's program and builds its pipeline: call it once
/// before `runApp` when something other than `BacklitApp` or `BacklitHost`
/// (which hold the web's first frame for it) hosts the look.
///
/// {@category Light}
Future<void> warmUpBacklit() => BacklitProgram.warmUp();

/// Every number the program takes, in its order. All of them are written for
/// every draw, so none is left from the piece drawn before. Not exported.
class BacklitNumbers {
  /// How many there are.
  static const int count = 52;

  /// The numbers.
  final Float32List values = Float32List(count);

  void _four(int at, double a, double b, double c, double d) {
    values[at] = a;
    values[at + 1] = b;
    values[at + 2] = c;
    values[at + 3] = d;
  }

  /// The piece's middle and half size.
  void box(double x, double y, double w, double h) => _four(0, x, y, w, h);

  /// Its corner radius, the device's pixels, its opacity, and whether the
  /// light is inside it.
  void shape(
    double radius,
    double dpr,
    double opacity, {
    required bool inside,
  }) => _four(4, radius, dpr, opacity, inside ? 1 : 0);

  /// The wall's colour, or the opening's.
  void wall(double r, double g, double b, {required bool pale}) =>
      _four(8, r, g, b, pale ? 1 : 0);

  /// The lamp's power, how far the piece is from the wall, how far the light
  /// reaches and its tail does.
  void glow(double power, double gap, double reach, double tail) =>
      _four(12, power, gap, reach, tail);

  /// The light under a pointer.
  void touch(double x, double y, double power, double radius) =>
      _four(16, x, y, power, radius);

  /// The light that runs round, how much of the lower lamp there is, and the
  /// reading direction.
  void run(double place, double power, double both, {required bool rtl}) =>
      _four(20, place, power, both, rtl ? -1 : 1);

  /// The lamps' colours, and how strong each is.
  void lamps(List<double> colors, double upper, double lower) {
    double linear(double v) => math.pow(v, 2.2).toDouble();
    _four(24, linear(colors[0]), linear(colors[1]), linear(colors[2]), upper);
    _four(28, linear(colors[3]), linear(colors[4]), linear(colors[5]), lower);
  }

  /// How far an opening is on, up to where, whether upward, and how much light
  /// there is.
  void level(double on, double to, double light, {required bool upward}) =>
      _four(32, on, to, upward ? 1 : 0, light);

  /// The wall's outline, and how softly light ends at it.
  void outline(double x, double y, double w, double h, double r, double soft) {
    _four(36, x, y, w, h);
    values[40] = r;
    values[41] = soft;
  }

  /// No outline near, and how softly light ends at the other edges.
  void noOutline(double soft) => outline(0, 0, 0, 0, -1, soft);

  /// The edges of what the piece scrolls in, and how much each counts.
  void view(BacklitEdges edges) {
    _four(44, edges.left, edges.top, edges.right, edges.bottom);
    _four(48, edges.atLeft, edges.atTop, edges.atRight, edges.atBottom);
  }

  /// Hands every number to [shader].
  void write(ui.FragmentShader shader) {
    for (var i = 0; i < count; i++) {
      shader.setFloat(i, values[i]);
    }
  }
}

/// Four edges light ends at, and how much each counts: 0 where nothing is cut.
/// Not exported.
class BacklitEdges {
  /// Where they are.
  double left = 0, top = 0, right = 0, bottom = 0;

  /// How much they count.
  double atLeft = 0, atTop = 0, atRight = 0, atBottom = 0;

  /// None.
  void clear() {
    left = top = right = bottom = 0;
    atLeft = atTop = atRight = atBottom = 0;
  }
}

/// Whether the first frame is held for the warm-up: on the web, where a
/// program is compiled on its first draw. Not exported.
bool backlitHoldsFirstFrame = kIsWeb;

/// The longest the first frame waits. Not exported.
Duration backlitFirstFrameHoldLimit = const Duration(seconds: 3);

bool _held = false;

/// Holds the app's first frame until the program is built, once per isolate,
/// so the browser's own loading screen covers it. Not exported.
void backlitHoldFirstFrame() {
  if (!backlitHoldsFirstFrame || _held || BacklitProgram.isWarm) {
    BacklitProgram.load();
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

  final limit = Timer(backlitFirstFrameHoldLimit, allow);
  unawaited(
    BacklitProgram.warmUp().whenComplete(() {
      limit.cancel();
      allow();
      SchedulerBinding.instance.ensureVisualUpdate();
    }),
  );
}
