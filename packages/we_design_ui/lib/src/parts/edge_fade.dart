import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawLinearGradient;

// Not exported.

/// Fades the edges of [child] behind which more can be scrolled to, sideways.
class WeEdgeFade extends StatefulWidget {
  /// Fades the edges of [child].
  const WeEdgeFade({super.key, this.enabled = true, required this.child});

  /// Whether the edges can fade.
  final bool enabled;

  /// The widget with the scroll view.
  final Widget child;

  @override
  State<WeEdgeFade> createState() => _WeEdgeFadeState();
}

class _WeEdgeFadeState extends State<WeEdgeFade> {
  double _left = 0, _right = 0;

  bool _read(ScrollMetrics metrics) {
    if (metrics.axis != Axis.horizontal || !metrics.hasContentDimensions) {
      return false;
    }
    final reversed = metrics.axisDirection == AxisDirection.left;
    final before = metrics.extentBefore.clamp(0.0, _FadeBox.reach);
    final after = metrics.extentAfter.clamp(0.0, _FadeBox.reach);
    final left = reversed ? after : before, right = reversed ? before : after;
    if (left != _left || right != _right) {
      setState(() {
        _left = left;
        _right = right;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (note) => _read(note.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (note) => _read(note.metrics),
          child: _Fade(
            left: widget.enabled ? _left : 0,
            right: widget.enabled ? _right : 0,
            child: widget.child,
          ),
        ),
      );
}

class _Fade extends SingleChildRenderObjectWidget {
  const _Fade({required this.left, required this.right, required super.child});

  final double left, right;

  @override
  _FadeBox createRenderObject(BuildContext context) => _FadeBox(left, right);

  @override
  void updateRenderObject(BuildContext context, _FadeBox box) =>
      box.fade(left, right);
}

class _FadeBox extends RenderProxyBox {
  _FadeBox(this._left, this._right);

  // How far in from the edge it fades.
  static const double reach = 28;

  double _left, _right;

  final _clip = LayerHandle<ClipRectLayer>();

  bool get _fades => _left > 0 || _right > 0;

  void fade(double left, double right) {
    if (left == _left && right == _right) return;
    final was = _fades;
    _left = left;
    _right = right;
    if (was != _fades) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _fades;

  @override
  ShaderMaskLayer? get layer => super.layer as ShaderMaskLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_fades || size.width < 2 * reach) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    const full = Color(0xFF000000);
    final share = reach / size.width;
    final mask = layer ??= ShaderMaskLayer();
    mask
      ..shader = RawLinearGradient(
        colors: [
          full.withValues(alpha: 1 - _left / reach),
          full,
          full,
          full.withValues(alpha: 1 - _right / reach),
        ],
        stops: [0, share, 1 - share, 1],
      ).createShader(Offset.zero & size)
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    // Where the row goes on, nothing of it shows past the edge. Elsewhere a line
    // round what has the focus may.
    final edge = Rect.fromLTRB(
      _left > 0 ? 0 : -reach,
      -reach,
      size.width + (_right > 0 ? 0 : reach),
      size.height + reach,
    );
    context.pushLayer(
      mask,
      (context, offset) => _clip.layer = context.pushClipRect(
        needsCompositing,
        offset,
        edge,
        super.paint,
        oldLayer: _clip.layer,
      ),
      offset,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
