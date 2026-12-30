/// The light for components that paint their own shape or handle their own
/// gestures.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';

/// Fades the light in a component that paints itself.
Widget glossAnimatedGlazePaint(
  BuildContext context,
  Color light,
  CustomPainter Function(Color light) painter, {
  Widget? child,
}) {
  Widget paint(Color value, Widget? content) =>
      CustomPaint(painter: painter(value), child: content);
  if (RawMotionPolicy.of(context).reduceMotion) return paint(light, child);
  return TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: light),
    duration: const Duration(milliseconds: 140),
    curve: Curves.easeOut,
    child: child,
    builder: (context, value, content) => paint(value!, content),
  );
}

/// A surface that lights up under the pointer while its child handles the
/// gestures, as for text or a drag.
class GlossGlazePointerSurface extends StatelessWidget {
  /// [child] on [decoration].
  const GlossGlazePointerSurface({
    super.key,
    required this.decoration,
    required this.enabled,
    this.child,
  });

  /// The surface for its other states.
  final GlossSurfaceDecoration decoration;

  /// Whether it reacts to the pointer.
  final bool enabled;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) => GlossGlazePointerBuilder(
    enabled: enabled,
    builder: (over, pressed) {
      final pointer = glossGlazeOf(GlossTheme.of(context).colors, {
        if (over) WidgetState.hovered,
        if (pressed) WidgetState.pressed,
      });
      final light = enabled && (pressed || pointer.a > decoration.focus.a)
          ? pointer
          : decoration.focus;
      return AnimatedGlossSurface(
        decoration: decoration.copyWith(
          focus: light,
          travel: pressed ? 1 : decoration.travel,
        ),
        child: child,
      );
    },
  );
}

/// Tells [builder] about the pointer without taking its child's gestures.
class GlossGlazePointerBuilder extends StatefulWidget {
  /// Follows the pointer over what [builder] builds.
  const GlossGlazePointerBuilder({
    super.key,
    required this.enabled,
    required this.builder,
  });

  /// Whether it reacts to the pointer.
  final bool enabled;

  /// Builds the component for the pointer's state.
  final Widget Function(bool hovered, bool pressed) builder;
  @override
  State<GlossGlazePointerBuilder> createState() =>
      _GlossGlazePointerBuilderState();
}

class _GlossGlazePointerBuilderState extends State<GlossGlazePointerBuilder> {
  bool _over = false;
  int? _pointer;

  // A pointer that went down here is still told when it lifts, even after
  // the part has left the tree (a press that closed its own sheet): by then
  // there is nothing to light.
  void _release(PointerEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    setState(() => _pointer = null);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.enabled
          ? (event) => setState(() => _pointer = event.pointer)
          : null,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: widget.builder(
        widget.enabled && _over,
        widget.enabled && _pointer != null,
      ),
    ),
  );
}
