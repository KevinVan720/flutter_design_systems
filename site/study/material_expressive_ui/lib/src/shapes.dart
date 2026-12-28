part of '../stint_material_expressive.dart';

/// A figure of the look's library filled with [color]. It turns into another one
/// on a spring, and so does its colour.
class _Figure extends StatelessWidget {
  const _Figure(
    this.shape, {
    required this.color,
    this.side = BorderSide.none,
    this.size,
    this.child,
  });

  final ExpressiveMaterialShape shape;
  final Color color;
  final BorderSide side;
  final double? size;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ExpressiveSpringColor(
    value: color,
    motion: ExpressiveMotionKey.defaultEffects,
    builder: (context, color, child) => ExpressiveSpringShape(
      value: ExpressiveMaterialShapeBorder(shape, side: side),
      motion: ExpressiveMotionKey.defaultSpatial,
      builder: (context, shape, child) => DecoratedBox(
        decoration: ShapeDecoration(shape: shape, color: color),
        child: child,
      ),
      child: child,
    ),
    child: SizedBox.square(dimension: size, child: child),
  );
}

/// The petals of a timer that has run for [elapsed]: more, the longer it runs.
ExpressiveMaterialShape _petalsOf(Duration elapsed) =>
    switch (elapsed.inMinutes) {
      < 15 => ExpressiveMaterialShape.cookie4Sided,
      < 30 => ExpressiveMaterialShape.cookie6Sided,
      < 60 => ExpressiveMaterialShape.cookie7Sided,
      < 120 => ExpressiveMaterialShape.cookie9Sided,
      _ => ExpressiveMaterialShape.cookie12Sided,
    };

/// [child] on a large figure that turns a step with each second of [elapsed].
/// Standing still, it is round.
class _TurningFigure extends StatelessWidget {
  const _TurningFigure({
    required this.elapsed,
    required this.color,
    required this.child,
  });

  /// How long the timer has run; null while none does.
  final Duration? elapsed;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final elapsed = this.elapsed;
    final figure = _Figure(
      elapsed == null ? ExpressiveMaterialShape.circle : _petalsOf(elapsed),
      color: color,
      child: const SizedBox.expand(),
    );
    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.center,
      children: [
        if (elapsed == null || context.still)
          figure
        else
          RepaintBoundary(
            child: ExpressiveSpringValue(
              // Once round in a minute, as a second hand.
              value: elapsed.inSeconds / 60,
              motion: ExpressiveMotionKey.fastSpatial,
              builder: (context, turns, child) =>
                  Transform.rotate(angle: turns * 2 * math.pi, child: child),
              child: figure,
            ),
          ),
        Center(child: child),
      ],
    );
  }
}

/// Whether a task is done: a plain outline until then, a flower after it.
class _Bloom extends StatelessWidget {
  const _Bloom({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      // As wide as a face, so that lists of both share their edges.
      dimension: 36,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ExpressiveSpringValue(
            value: done ? 32 : 24,
            motion: ExpressiveMotionKey.fastSpatial,
            builder: (context, size, _) => _Figure(
              done
                  ? ExpressiveMaterialShape.flower
                  : ExpressiveMaterialShape.cookie4Sided,
              size: size.clamp(20, 40),
              color: done
                  ? colors.primary
                  : colors.primary.withValues(alpha: 0),
              side: done
                  ? BorderSide.none
                  : BorderSide(color: colors.outline, width: 2),
            ),
          ),
          ExpressiveSpringValue(
            value: done ? 1 : 0,
            motion: ExpressiveMotionKey.fastSpatial,
            builder: (context, scale, child) =>
                Transform.scale(scale: math.max(0, scale), child: child),
            child: ExpressiveIcon(
              ExpressiveSymbols.check,
              size: 18,
              weight: 700,
              color: colors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
