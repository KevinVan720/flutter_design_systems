import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// A page's ground as one picture, for the pieces whose edge bends it. It is
/// taken once, when the ground has painted, and again when that changes: not
/// while the page scrolls. Not exported.
class HyperPicture extends ChangeNotifier {
  _RenderKept? _from;
  ui.Image? _image;

  /// Whether a piece shows it.
  bool get isWanted => hasListeners;

  /// What was taken; null before the first frame, and while the ground moves
  /// by itself, as a film does.
  ui.Image? get image => _image;

  /// How far the ground has come in, from 0 to 1.
  double get strength => _from?._fade?.value ?? 1;

  /// The colour it comes in over; null where that was another picture.
  Color? before;

  void _fades() => notifyListeners();

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    if (_image == null) _from?._ask();
  }

  void _put(ui.Image? image) {
    final old = _image;
    if (image == null && old == null) return;
    _image = image;
    notifyListeners();
    // What is on the screen may still show it in this frame.
    if (old != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void dispose() {
    _from = null;
    _image?.dispose();
    _image = null;
    super.dispose();
  }
}

/// Keeps [child] as a picture in [picture]. Not exported.
class HyperKept extends SingleChildRenderObjectWidget {
  /// Keeps [child].
  const HyperKept({super.key, required this.picture, this.fade, super.child});

  /// Where it is kept.
  final HyperPicture picture;

  /// How it comes in; null when it is simply there.
  final Animation<double>? fade;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderKept(
    picture,
    MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
    fade,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderKept)
        ..picture = picture
        ..fade = fade
        ..ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
}

class _RenderKept extends RenderRepaintBoundary {
  _RenderKept(this._picture, this._ratio, this._fade);

  Animation<double>? _fade;
  set fade(Animation<double>? value) {
    if (value == _fade) return;
    if (attached) {
      _fade?.removeListener(_faded);
      value?.addListener(_faded);
    }
    _fade = value;
  }

  void _faded() {
    if (_picture._from == this) _picture._fades();
  }

  HyperPicture _picture;
  set picture(HyperPicture value) {
    if (value == _picture) return;
    if (_picture._from == this) _picture._from = null;
    _picture = value;
    if (attached) value._from = this;
    markNeedsPaint();
  }

  double _ratio;
  set ratio(double value) {
    if (value == _ratio) return;
    _ratio = value;
    markNeedsPaint();
  }

  bool _asked = false;

  // When it painted last, and how many times without a pause.
  Duration _last = Duration.zero;
  int _runs = 0;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    // The newest ground is the one that counts.
    _picture._from = this;
    _fade?.addListener(_faded);
  }

  @override
  void detach() {
    if (_picture._from == this) _picture._from = null;
    _fade?.removeListener(_faded);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final now = SchedulerBinding.instance.currentFrameTimeStamp;
    _runs = now - _last < const Duration(milliseconds: 150) ? _runs + 1 : 0;
    _last = now;
    _ask();
  }

  void _ask() {
    if (_asked) return;
    _asked = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _asked = false;
        if (attached && _picture._from == this) _take();
      })
      ..ensureVisualUpdate();
  }

  void _take() {
    if (!_picture.isWanted || !hasSize || size.isEmpty) return;
    // Taking every frame of a film costs more than the edge is worth.
    if (_runs > 6) return _picture._put(null);
    if (layer == null || (kDebugMode && debugNeedsPaint)) return;
    // At most four million pixels: enough for a sharp edge on any window.
    final most = math.sqrt(4e6 / (size.width * size.height));
    _picture._put(toImageSync(pixelRatio: math.min(_ratio, most)));
  }
}

/// The program that bends the edge. Not exported.
abstract final class HyperBend {
  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  /// Tells when it is there.
  static final HyperReady isReady = HyperReady();

  /// A shader of it; null until it is loaded, and where it can't be.
  static ui.FragmentShader? shader() {
    final program = _program;
    if (program != null) return program.fragmentShader();
    load();
    return null;
  }

  /// Loads it, once.
  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    for (final asset in const [
      'packages/hyper_design_ui/shaders/bend.frag',
      // The package's own tests find it without its name.
      'shaders/bend.frag',
    ]) {
      try {
        _program = await ui.FragmentProgram.fromAsset(asset);
        isReady._set();
        return;
      } on Object {
        // Without it a piece has a flat edge.
      }
    }
  }
}

/// Says once that something is there. It lives as long as the app, and has
/// nothing to be disposed of. Not exported.
class HyperReady implements Listenable {
  final Set<VoidCallback> _waiting = {};

  /// Whether it is there.
  bool get value => _value;
  bool _value = false;

  void _set() {
    _value = true;
    for (final call in _waiting.toList()) {
      call();
    }
    _waiting.clear();
  }

  @override
  void addListener(VoidCallback listener) {
    if (!_value) _waiting.add(listener);
  }

  @override
  void removeListener(VoidCallback listener) => _waiting.remove(listener);
}
