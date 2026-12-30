// A part out of use keeps its moulding and its colours move toward the ground, so it reads as part of the wall rather
// than a control behind glass.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// How far the colours of a disabled component move towards the background, from 0 to 1.
const double _towardGround = .5;

/// Draws [child] as disabled: all its colours move halfway towards the background, but nothing becomes transparent.
/// Neumorphism's components do this by themselves; use it for one of your own.
///
/// ```dart
/// NeumorphicOutOfUse(off: onPressed == null, child: face)
/// ```
class NeumorphicOutOfUse extends StatelessWidget {
  /// A widget that is disabled when [off].
  const NeumorphicOutOfUse({super.key, required this.off, required this.child});

  /// Whether it is disabled.
  final bool off;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final under =
        context.dependOnInheritedWidgetOfExactType<_Off>()?.active ?? false;
    final motion = NeumorphicMotion.of(context);
    final ground = NeumorphicTheme.of(context).colors.background;
    // Going out of use and back is one motion: the colours, and with them the light and shade, ease toward the ground
    // together. The wrappers stay in the tree, so nothing remounts.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: off ? 1 : 0),
      duration: motion.state,
      curve: motion.standard,
      child: child,
      builder: (context, amount, child) => _TowardGround(
        amount > 0 && !under ? ground : null,
        amount,
        child: _Off(active: off && !under, child: child!),
      ),
    );
  }
}

/// Tells the widgets inside it that their colours are changed already.
class _Off extends InheritedWidget {
  const _Off({required this.active, required super.child});
  final bool active;

  @override
  bool updateShouldNotify(_Off oldWidget) => oldWidget.active != active;
}

class _TowardGround extends SingleChildRenderObjectWidget {
  const _TowardGround(this.ground, this.amount, {super.child});
  final Color? ground;
  final double amount;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTowardGround(ground, amount);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTowardGround)
        ..ground = ground
        ..amount = amount;
}

class _RenderTowardGround extends RenderProxyBox {
  _RenderTowardGround(this._ground, this._amount);

  double _amount;
  set amount(double value) {
    if (value == _amount) return;
    _amount = value;
    markNeedsPaint();
  }

  Color? _ground;
  set ground(Color? value) {
    if (value == _ground) return;
    final changed = (value == null) != (_ground == null);
    _ground = value;
    if (changed) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _ground != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    final g = _ground;
    if (g == null || child == null) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final toward = _towardGround * _amount.clamp(0.0, 1.0);
    final k = 1 - toward;
    layer = context.pushColorFilter(
      offset,
      ColorFilter.matrix(<double>[
        k, 0, 0, 0, toward * g.r * 255, //
        0, k, 0, 0, toward * g.g * 255, //
        0, 0, k, 0, toward * g.b * 255, //
        0, 0, 0, 1, 0, //
      ]),
      super.paint,
      oldLayer: layer as ColorFilterLayer?,
    );
  }
}
