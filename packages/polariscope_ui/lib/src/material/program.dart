import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'lut.dart';
import 'resting.dart';

/// The program's asset. The package's own tests know it without the package's
/// name.
@visibleForTesting
String programAsset = 'packages/polariscope_ui/shaders/polariscope.frag';

/// The material's one shader program and its colour table.
///
/// Every Polariscope part draws through this program, with the same paint, so
/// the renderer compiles it once. Flutter tests cannot load a package's
/// shader asset: [load] then completes with null, and every part lays out
/// and paints its content without the material.
abstract final class PolariscopeMaterial {
  static ui.FragmentProgram? _program;
  static ui.Image? _lut;
  static Future<bool>? _loading;
  static Future<void>? _warming;
  static bool _warm = false;

  /// The program, once loaded.
  static ui.FragmentProgram? get programOrNull => _program;

  /// The colour table, once uploaded.
  static ui.Image? get colorTableOrNull => _lut;

  /// Whether the program and the table are loaded.
  static bool get isLoaded => _program != null && _lut != null;

  /// Whether [warmUp] has finished, successfully or not.
  static bool get isWarm => _warm;

  /// Floats the program takes: 27 vec4 uniform declarations.
  static const int uniformFloats = 27 * 4;

  // Lives as long as the app: a listenable of its own, not a ChangeNotifier
  // (which leak tracking would count as never disposed).
  static final _Ready _ready = _Ready();

  /// True once the program and the table are loaded; parts listen to it so the
  /// material appears in the first frame after loading.
  static ValueListenable<bool> get ready => _ready;

  /// Loads the program and uploads the colour table; completes with whether
  /// both are available.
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

  /// Loads the program and runs it once off screen, so the renderer builds its
  /// pipeline before the first part paints.
  ///
  /// Call it before `runApp` to keep the first touch of every part free of a
  /// compile; [PolariscopeApp] holds its first frame for it on its own.
  ///
  /// ```dart
  /// Future<void> main() async {
  ///   WidgetsFlutterBinding.ensureInitialized();
  ///   await warmUpPolariscope();
  ///   runApp(const MyApp());
  /// }
  /// ```
  static Future<void> warmUp() => _warming ??= _warmUp();

  /// The program with every feature off, on eight pixels, clear: the cheapest
  /// run, but a run, which is what makes the renderer build it. Null until it is
  /// loaded.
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

/// The one paint every part draws its material with.
abstract final class PolariscopePaint {
  /// A paint for [shader]: not anti-aliased (the shader computes coverage),
  /// source-over, its opacity a uniform scaled by [opacityScale].
  ///
  /// On the web the renderer builds the program twice over, once for an
  /// opaque paint and once for a paint with alpha (it folds a fading layer
  /// round a single draw into that draw's alpha). So there the paint is a
  /// hair short of opaque, every draw takes the one program, and the shader
  /// makes up the difference: the first visit builds one program, not two.
  static Paint forShader(ui.FragmentShader shader) => Paint()
    ..shader = shader
    ..isAntiAlias = false
    ..color = const Color.fromARGB(kIsWeb ? 254 : 255, 0, 0, 0);

  /// What a part's opacity is scaled by in the shader, to make up for the
  /// paint's own alpha.
  static const double opacityScale = kIsWeb ? 255 / 254 : 1;
}

/// Loads the Polariscope material and runs it once before the first frame.
///
/// See [PolariscopeMaterial.warmUp].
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
