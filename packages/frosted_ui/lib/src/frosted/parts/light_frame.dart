import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

import 'plain_web.dart';

/// The box one light is laid over: the app below a host. A page's backdrop
/// under it ([FrostedAnchoredLight]) paints the part of that one light that
/// falls in its own box, so pages standing side by side (a list beside its
/// detail, a page beside the navigation) show one continuous light, never
/// two meeting in a straight seam.
class FrostedLightFrame extends SingleChildRenderObjectWidget {
  /// The frame round [child].
  const FrostedLightFrame({super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLightFrame();
}

class _RenderLightFrame extends RenderProxyBox implements RawPaintsNothing {
  final Set<_RenderAnchoredLight> _lights = <_RenderAnchoredLight>{};
  final _KeptWashes _washes = _KeptWashes();

  @override
  void dispose() {
    _washes.dispose();
    super.dispose();
  }

  @override
  void performLayout() {
    final before = hasSize ? size : null;
    super.performLayout();
    // A light whose own box kept its size still spans the frame's: it
    // paints again when the frame changes size.
    if (before != size) {
      for (final light in _lights) {
        light.markNeedsPaint();
      }
    }
  }
}

/// A light that is soft all over ([paint]: gradients as wide as the window),
/// with nothing sharp in it but its [paintDetail]. A [FrostedAnchoredLight]
/// draws the soft part once for a size and keeps it as a picture; the page
/// over it moves without the gradients being worked out again (on the web it is
/// painted as any other).
abstract class FrostedWashPainter extends CustomPainter {
  /// A const constructor for the lights' own.
  const FrostedWashPainter();

  /// What is drawn sharp over the light (the stars of a night sky).
  void paintDetail(Canvas canvas, Size size) {}
}

// The washes painted over one frame, each kept as a picture of the screen's own
// pixels: in a smaller one the grain a renderer lays into a gradient would
// show as a pattern.
class _KeptWashes {
  // A window of a 4K screen, 33 MB; a larger one is painted anew.
  static const double _most = 3840 * 2160;

  final List<(FrostedWashPainter, ui.Image)> _pictures = [];
  (Size, double)? _at;

  /// Paints [wash] over [size] from its picture. The pictures of all but the
  /// [shown] go.
  void paint(
    Canvas canvas,
    Size size,
    double ratio,
    FrostedWashPainter wash, {
    required Iterable<CustomPainter?> shown,
  }) {
    // On the web a picture is read back from the chip, too slow for a window
    // that is being resized.
    if (kIsWeb || size.width * size.height * ratio * ratio > _most) {
      dispose();
      wash.paint(canvas, size);
      return;
    }
    if (size.isEmpty) return;
    if (_at != (size, ratio)) dispose();
    _at = (size, ratio);
    _pictures.removeWhere((kept) {
      if (shown.any((other) => _same(kept.$1, other))) return false;
      kept.$2.dispose();
      return true;
    });
    final picture = _of(wash, size, ratio);
    final pixels = Size(picture.width.toDouble(), picture.height.toDouble());
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawImageRect(
        picture,
        Offset.zero & pixels,
        Offset.zero & pixels / ratio,
        Paint()..filterQuality = FilterQuality.low,
      )
      ..restore();
  }

  static bool _same(FrostedWashPainter kept, CustomPainter? other) =>
      other.runtimeType == kept.runtimeType && !other!.shouldRepaint(kept);

  ui.Image _of(FrostedWashPainter wash, Size size, double ratio) {
    for (final (kept, picture) in _pictures) {
      if (_same(kept, wash)) return picture;
    }
    final recorder = ui.PictureRecorder();
    wash.paint(Canvas(recorder)..scale(ratio), size);
    final recorded = recorder.endRecording();
    final picture = recorded.toImageSync(
      (size.width * ratio - .001).ceil(),
      (size.height * ratio - .001).ceil(),
    );
    recorded.dispose();
    _pictures.add((wash, picture));
    return picture;
  }

  void dispose() {
    for (final (_, picture) in _pictures) {
      picture.dispose();
    }
    _pictures.clear();
  }
}

/// A backdrop's light, laid over the nearest [FrostedLightFrame] and painted
/// within its own box: [painter] (or [decoration]) drawn at the frame's size
/// from the frame's corner. Where it stands is taken from layout, not from a
/// transition's movement, so a page sliding in carries its part of the
/// light with it. With no frame above it (or a sliver between them) it lays
/// the light over its own box.
class FrostedAnchoredLight extends LeafRenderObjectWidget {
  /// A light drawn by [painter] or [decoration] (one of them).
  const FrostedAnchoredLight({this.painter, this.decoration, super.key})
    : assert((painter == null) != (decoration == null));

  /// The light, painted at the frame's size.
  final CustomPainter? painter;

  /// The light as a decoration (an image backdrop), painted at the frame's
  /// size.
  final Decoration? decoration;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderAnchoredLight(
    painter: painter,
    decoration: decoration,
    configuration: createLocalImageConfiguration(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderAnchoredLight)
      ..painter = painter
      ..decoration = decoration
      ..configuration = createLocalImageConfiguration(context);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<CustomPainter>('painter', painter))
      ..add(DiagnosticsProperty<Decoration>('decoration', decoration));
  }
}

class _RenderAnchoredLight extends RenderBox {
  _RenderAnchoredLight({
    required this._configuration,
    this._painter,
    this._decoration,
  });

  _RenderLightFrame? _frame;

  // What it keeps with no frame above it, or a sliver between them.
  _KeptWashes? _own;

  CustomPainter? _painter;
  set painter(CustomPainter? value) {
    final old = _painter;
    if (identical(old, value)) return;
    _painter = value;
    if (old == null ||
        value == null ||
        value.runtimeType != old.runtimeType ||
        value.shouldRepaint(old)) {
      markNeedsPaint();
    }
  }

  Decoration? _decoration;
  BoxPainter? _boxPainter;
  set decoration(Decoration? value) {
    if (value == _decoration) return;
    _boxPainter?.dispose();
    _boxPainter = null;
    _decoration = value;
    markNeedsPaint();
  }

  ImageConfiguration _configuration;
  set configuration(ImageConfiguration value) {
    if (value == _configuration) return;
    _configuration = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var node = parent;
    while (node != null && node is! _RenderLightFrame) {
      node = node.parent;
    }
    _frame = node as _RenderLightFrame?;
    _frame?._lights.add(this);
  }

  @override
  void detach() {
    _frame?._lights.remove(this);
    _frame = null;
    _boxPainter?.dispose();
    _boxPainter = null;
    super.detach();
  }

  @override
  void dispose() {
    _boxPainter?.dispose();
    _boxPainter = null;
    _own?.dispose();
    super.dispose();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => false;

  /// Where this box stands in its frame, by the offsets layout gave each box
  /// between them (a proxy's child stands at its corner); null when
  /// something other than a box stands between (a sliver), or there is no
  /// frame.
  Offset? _place() {
    final frame = _frame;
    if (frame == null || !frame.hasSize) return null;
    var at = Offset.zero;
    RenderObject node = this;
    while (!identical(node, frame)) {
      final up = node.parent;
      if (up is! RenderBox) return null;
      if (node.parentData case final BoxParentData data) at += data.offset;
      node = up;
    }
    return at;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final place = _place();
    final canvas = context.canvas..save();
    // Its part of the frame's light, cut to its own box; with no frame, the
    // light over its own box, painted as a CustomPaint or a DecoratedBox
    // paints it.
    final whole = place == null ? size : _frame!.size;
    // In a browser glass shows it small, where a soft edge would ask the graphics
    // card for programs that nothing else needs.
    if (place != null) {
      canvas.clipRect(offset & size, doAntiAlias: !frostedOnWeb);
    }
    final origin = offset - (place ?? Offset.zero);
    canvas.translate(origin.dx, origin.dy);
    if (_painter case final FrostedWashPainter wash) {
      (place == null ? _own ??= _KeptWashes() : _frame!._washes).paint(
        canvas,
        whole,
        _configuration.devicePixelRatio ?? 1,
        wash,
        shown: place == null
            ? [wash]
            : _frame!._lights.map((light) => light._painter),
      );
      wash.paintDetail(canvas, whole);
    } else if (_painter case final painter?) {
      painter.paint(canvas, whole);
    } else if (_decoration case final decoration?) {
      (_boxPainter ??= decoration.createBoxPainter(
        markNeedsPaint,
      )).paint(canvas, Offset.zero, _configuration.copyWith(size: whole));
    }
    canvas.restore();
  }
}
