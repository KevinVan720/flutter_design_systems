import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'lut.dart';
import 'resting.dart';

/// The path of the shader. The package's own tests use one without the
/// package's name.
@visibleForTesting
String programAsset = 'packages/polariscope_ui/shaders/polariscope.frag';

/// The shader that draws the plastic, and its table of colours.
///
/// Widget tests can't load it. Components are then laid out and show their
/// content, but no plastic.
abstract final class PolariscopeMaterial {
  static ui.FragmentProgram? _program;
  static ui.Image? _lut;
  static Future<bool>? _loading;
  static Future<void>? _warming;
  static bool _warm = false;

  /// The shader; null until it is loaded.
  static ui.FragmentProgram? get programOrNull => _program;

  /// The table of colours; null until it is loaded.
  static ui.Image? get colorTableOrNull => _lut;

  /// Whether the shader and the table are loaded.
  static bool get isLoaded => _program != null && _lut != null;

  /// Whether [warmUp] has finished, with or without success.
  static bool get isWarm => _warm;

  /// The number of values that the shader takes.
  static const int uniformFloats = 27 * 4;

  // Lives as long as the app: a listenable of its own, not a ChangeNotifier
  // (which leak tracking would count as never disposed).
  static final _Ready _ready = _Ready();

  /// Whether the shader and the table are loaded, for a widget that has to
  /// rebuild then.
  static ValueListenable<bool> get ready => _ready;

  /// Loads the shader and the table. The result is whether both are there.
  static Future<bool> load() {
    if (isLoaded) return Future<bool>.value(true);
    return _loading ??= _load();
  }

  static Future<bool> _load() async {
    try {
      final results = await Future.wait<Object>([
        ui.FragmentProgram.fromAsset(programAsset),
        _upload(),
      ], cleanUp: (loaded) => loaded is ui.Image ? loaded.dispose() : null);
      _program = results[0] as ui.FragmentProgram;
      _lut = results[1] as ui.Image;
      _ready.value = true;
      return true;
    } catch (_) {
      // Tests, or an asset that failed to load: the next part to mount asks
      // again on the web, where a load can fail transiently.
      if (kIsWeb) _loading = null;
      return false;
    }
  }

  static Future<ui.Image> _upload() {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      // The resting colours lie under the table's own rows.
      (BytesBuilder()
            ..add(MichelLevyTable.instance.rgba())
            ..add(restingRows())
            ..add(
              Uint8List(
                kPolariscopeLutWidth *
                    4 *
                    (kPolariscopeLutTable - kPolariscopeLutRows - kRestingRows),
              ),
            ))
          .takeBytes(),
      kPolariscopeLutWidth,
      kPolariscopeLutTable,
      ui.PixelFormat.rgba8888,
      done.complete,
    );
    return done.future;
  }

  /// Loads the shader and draws with it once, so that the first press doesn't
  /// have to wait.
  ///
  /// [PolariscopeApp] calls it by itself. Another app calls it before `runApp`.
  ///
  /// ```dart
  /// Future<void> main() async {
  ///   WidgetsFlutterBinding.ensureInitialized();
  ///   await warmUpPolariscope();
  ///   runApp(const MyApp());
  /// }
  /// ```
  static Future<void> warmUp() => _warming ??= _warmUp();

  /// The shader with everything turned off, to draw with it once; null until it
  /// is loaded.
  static ui.FragmentShader? shaderAtRest() {
    if (!isLoaded) return null;
    final shader = _program!.fragmentShader();
    for (var i = 0; i < uniformFloats; i++) {
      shader.setFloat(i, 0);
    }
    return shader
      ..setFloat(0, 8)
      ..setFloat(1, 8)
      ..setFloat(6, 1)
      ..setImageSampler(0, _lut!, filterQuality: FilterQuality.low);
  }

  static Future<void> _warmUp() async {
    // A browser runs what is drawn off screen on a surface of its own, and
    // would build the program there and once more for the page. The host draws
    // it once on the page instead.
    if (await load() && !kIsWeb) {
      try {
        // The paint is the parts' own paint.
        final shader = shaderAtRest()!..setFloat(7, 1);
        // Twice: Skia folds an opacity layer round a single draw into that
        // draw's paint alpha, which is another program where the paint is
        // opaque (not on the web, see [PolariscopePaint.forShader]). The parts
        // never fade themselves; ui_core fades a dialog under Reduce Motion
        // and the toasts as a modal opens, and those draws must not compile
        // then.
        final recorder = ui.PictureRecorder();
        Canvas(recorder)
          ..drawRect(
            const Rect.fromLTWH(0, 0, 8, 8),
            PolariscopePaint.forShader(shader),
          )
          ..drawRect(
            const Rect.fromLTWH(0, 0, 8, 8),
            PolariscopePaint.forShader(shader)..color = const Color(0x80000000),
          );
        final picture = recorder.endRecording();
        // Larger than every warm-up draw: the renderer turns an opaque draw
        // over a whole target into a clear and drops the draws before it.
        final image = picture.toImageSync(64, 64);
        await image.toByteData();
        image.dispose();
        picture.dispose();
        shader.dispose();
      } catch (_) {
        // A backend that refuses the off-screen draw builds the pipeline on the
        // first real frame instead.
      }
    }
    _warm = true;
  }
}

/// The paint that every component uses for the plastic.
abstract final class PolariscopePaint {
  /// A paint for [shader].
  static Paint forShader(ui.FragmentShader shader) => Paint()
    ..shader = shader
    ..isAntiAlias = false
    ..color = const Color.fromARGB(kIsWeb ? 254 : 255, 0, 0, 0);

  /// By how much the shader multiplies its opacity in a browser, where the
  /// paint isn't quite opaque.
  static const double opacityScale = kIsWeb ? 255 / 254 : 1;
}

/// Loads the shader and draws with it once, before the first frame. See
/// [PolariscopeMaterial.warmUp].
Future<void> warmUpPolariscope() => PolariscopeMaterial.warmUp();

class _Ready implements ValueListenable<bool> {
  final List<VoidCallback> _listeners = [];
  bool _value = false;

  @override
  bool get value => _value;

  set value(bool v) {
    if (v == _value) return;
    _value = v;
    for (final l in List<VoidCallback>.of(_listeners)) {
      l();
    }
  }

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);
}
