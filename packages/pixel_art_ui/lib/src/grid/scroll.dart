import 'package:flutter/widgets.dart';

import 'grid.dart';

/// A scroll controller that moves by whole art pixels, so that a list stays
/// sharp while it scrolls.
///
/// ```dart
/// final controller = PixelScrollController(grid: PixelGrid.of(context));
/// ListView(controller: controller, children: rows)
/// ```
///
/// {@category Grid}
class PixelScrollController extends ScrollController {
  /// A controller for [grid].
  PixelScrollController({
    required this.grid,
    super.initialScrollOffset,
    super.keepScrollOffset,
    super.debugLabel,
  });

  /// The grid. Set it again when the device pixel ratio changes.
  PixelGrid grid;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _PixelScrollPosition(
    grid: () => grid,
    physics: physics,
    context: context,
    initialPixels: grid.round(initialScrollOffset) * grid.unit,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

class _PixelScrollPosition extends ScrollPositionWithSingleContext {
  _PixelScrollPosition({
    required this.grid,
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  final PixelGrid Function() grid;

  double _snap(double value) {
    final g = grid();
    return value.isFinite ? g.round(value) * g.unit : value;
  }

  @override
  double setPixels(double newPixels) => super.setPixels(_snap(newPixels));

  @override
  void forcePixels(double value) => super.forcePixels(_snap(value));

  @override
  void correctPixels(double value) => super.correctPixels(_snap(value));
}

/// Scroll physics that end on a whole art pixel.
///
/// {@category Grid}
class PixelScrollPhysics extends ScrollPhysics {
  /// Physics for [grid].
  const PixelScrollPhysics({required this.grid, super.parent});

  /// The grid.
  final PixelGrid grid;

  @override
  PixelScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      PixelScrollPhysics(grid: grid, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final inner = super.createBallisticSimulation(position, velocity);
    return inner == null ? null : _SnappedSimulation(inner, grid);
  }
}

class _SnappedSimulation extends Simulation {
  _SnappedSimulation(this.inner, this.grid) : super(tolerance: inner.tolerance);

  final Simulation inner;
  final PixelGrid grid;

  @override
  double x(double time) => grid.round(inner.x(time)) * grid.unit;

  @override
  double dx(double time) => inner.dx(time);

  @override
  bool isDone(double time) => inner.isDone(time);
}

/// Makes [child] a whole number of art pixels large, so that a bar at the
/// bottom or at the end is on the grid too.
///
/// A strip thinner than an art pixel can be left over; it is filled with
/// [color].
///
/// {@category Grid}
class PixelViewport extends StatelessWidget {
  /// Fits [child] to the grid.
  const PixelViewport({super.key, required this.color, required this.child});

  /// The colour of the strip that is left over.
  final Color color;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return ColoredBox(
      color: color,
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: grid.floorExtent(constraints.maxWidth),
            height: grid.floorExtent(constraints.maxHeight),
            child: child,
          ),
        ),
      ),
    );
  }
}
