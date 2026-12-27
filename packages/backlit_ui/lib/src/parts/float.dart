import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../light/surface.dart';
import 'common.dart';

/// A panel that floats over the page and opens with [animation]: the panel
/// comes first, then what is on it from under a cover of the panel's colour,
/// its light last. No part of it is drawn through a layer of its own, whose
/// shaders would have to be built at the first opening. It is a wall for what
/// stands on it. Not exported.
class BacklitFloat extends StatefulWidget {
  /// Opens [child] on a panel with [face].
  const BacklitFloat({
    super.key,
    required this.part,
    required this.face,
    required this.animation,
    this.dimmed = const Color(0x00000000),
    this.overhang = EdgeInsets.zero,
    required this.child,
  });

  /// The part it belongs to.
  final BacklitPart part;

  /// Its face when it is open.
  final BacklitFace face;

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// What dims the page under it: its light falls on the dimmed page.
  final Color dimmed;

  /// How far it is drawn past [child], off the screen.
  final EdgeInsets overhang;

  /// What is on it.
  final Widget child;

  @override
  State<BacklitFloat> createState() => _BacklitFloatState();
}

class _BacklitFloatState extends State<BacklitFloat> {
  bool _lit = false;

  // When the light comes on, of the whole way.
  static const _light = 0.6;

  @override
  void initState() {
    super.initState();
    widget.animation?.addListener(_moved);
    _lit = _open;
  }

  @override
  void didUpdateWidget(BacklitFloat old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      old.animation?.removeListener(_moved);
      widget.animation?.addListener(_moved);
      _lit = _open;
    }
  }

  @override
  void dispose() {
    widget.animation?.removeListener(_moved);
    super.dispose();
  }

  bool get _open => (widget.animation?.value ?? 1) >= _light;

  void _moved() {
    if (_open != _lit) setState(() => _lit = _open);
  }

  @override
  Widget build(BuildContext context) {
    final face = widget.part.face(widget.face);
    final animation = widget.animation;
    return BacklitSurface(
      face: _lit ? face : face.unlit(),
      effects: widget.part.effects,
      isWall: true,
      over: Color.alphaBlend(widget.dimmed, widget.part.colors.wall),
      overhang: widget.overhang,
      opacity: animation?.drive(CurveTween(curve: const Interval(0, 0.45))),
      child: animation == null
          ? widget.child
          : _Cover(
              animation: animation,
              color: face.fill,
              radius: face.radius,
              child: widget.child,
            ),
    );
  }
}

class _Cover extends SingleChildRenderObjectWidget {
  const _Cover({
    required this.animation,
    required this.color,
    required this.radius,
    super.child,
  });

  final Animation<double> animation;
  final Color color;
  final double radius;

  @override
  _RenderCover createRenderObject(BuildContext context) =>
      _RenderCover(animation, color, radius);

  @override
  void updateRenderObject(BuildContext context, _RenderCover renderObject) {
    renderObject
      ..animation = animation
      ..color = color
      ..radius = radius;
  }
}

class _RenderCover extends RenderProxyBox {
  _RenderCover(this._animation, this._color, this._radius);

  Animation<double> _animation;
  set animation(Animation<double> value) {
    if (value == _animation) return;
    if (attached) _animation.removeListener(markNeedsPaint);
    _animation = value;
    if (attached) _animation.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  double _radius;
  set radius(double value) {
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _animation.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _animation.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final t = _animation.value;
    if (t < 0.4) return;
    super.paint(context, offset);
    if (t >= 1) return;
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(
        offset & size,
        Radius.circular(_radius.clamp(0, size.shortestSide / 2)),
      ),
      Paint()..color = _color.withValues(alpha: 1 - (t - 0.4) / 0.6),
    );
  }
}
