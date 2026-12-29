import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'surface.dart';

// Not exported.

/// The wave after a press: a ring in the colour of what was pressed, which
/// grows to 6 round it and fades. A phone has none, and nobody who asks for
/// less motion.
class AntWave extends StatefulWidget {
  /// Gives [builder] a way to start the wave, and one to draw it round a
  /// piece.
  const AntWave({super.key, this.quick = false, required this.builder});

  /// Whether it is over in 300 ms, for a small box, and not in two seconds.
  final bool quick;

  /// Builds the part.
  final Widget Function(BuildContext context, AntWaveState wave) builder;

  @override
  State<AntWave> createState() => AntWaveState();
}

/// Starts and draws the wave of an [AntWave].
class AntWaveState extends State<AntWave> with SingleTickerProviderStateMixin {
  AnimationController? _clock;

  /// Lets a wave go.
  void play() {
    if (AntTheme.of(context).isMobile || rawReduceMotionOf(context)) return;
    final first = _clock == null;
    (_clock ??= AnimationController(vsync: this))
      ..duration = widget.quick ? antSlow : const Duration(seconds: 2)
      ..forward(from: 0);
    if (first) setState(() {});
  }

  /// [child], a box with [corners], with the wave round it in [color].
  Widget round({
    required Color color,
    required BorderRadius corners,
    required Widget child,
  }) => _Ring(
    clock: _clock,
    quick: widget.quick,
    color: color,
    corners: corners,
    child: child,
  );

  @override
  void dispose() {
    _clock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, this);
}

class _Ring extends SingleChildRenderObjectWidget {
  const _Ring({
    required this.clock,
    required this.quick,
    required this.color,
    required this.corners,
    super.child,
  });

  final Animation<double>? clock;
  final bool quick;
  final Color color;
  final BorderRadius corners;

  @override
  _RenderRing createRenderObject(BuildContext context) => _RenderRing(this);

  @override
  void updateRenderObject(BuildContext context, _RenderRing box) =>
      box.ring = this;
}

class _RenderRing extends RenderProxyBox {
  _RenderRing(this._ring);

  _Ring _ring;
  set ring(_Ring value) {
    if (attached && value.clock != _ring.clock) {
      _ring.clock?.removeListener(markNeedsPaint);
      value.clock?.addListener(markNeedsPaint);
    }
    _ring = value;
    if (_ring.clock?.isAnimating ?? false) markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _ring.clock?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _ring.clock?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  Rect get paintBounds => (Offset.zero & size).inflate(6);

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final t = _ring.clock?.value ?? 1;
    if (t >= 1) return;
    final double grown, seen;
    if (_ring.quick) {
      grown = seen = antEaseInOut.transform(t);
    } else {
      // The ring is out after 0.4 s, and gone after 2.
      grown = antEaseOutCirc.transform((t * 5).clamp(0, 1));
      seen = antEaseOutCirc.transform(t);
    }
    final box = _ring.corners.toRRect(offset & size).scaleRadii();
    context.canvas.drawDRRect(
      RawCornerBorder.outsetRRect(box, 6 * grown),
      box,
      Paint()
        ..color = _ring.color.withValues(
          alpha: _ring.color.a * 0.2 * (1 - seen),
        ),
    );
  }
}
