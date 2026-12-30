import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

import '../face/scene.dart';
import '../theme/style.dart';
import 'common.dart';

/// Tells the pages of a scaffold what floats at its foot. Not exported.
class HyperFootScope extends InheritedWidget {
  /// Tells [child].
  const HyperFootScope({
    super.key,
    required this.floats,
    required this.hides,
    required this.safe,
    required this.layers,
    required super.child,
  });

  /// Whether a bar floats there, as on a phone.
  final bool floats;

  /// Whether the bar goes away with a place's first page.
  final bool hides;

  /// The screen's own room at its foot, which is there without a bar too.
  final double safe;

  /// The bar's styles.
  final List<HyperStyle?> layers;

  @override
  bool updateShouldNotify(HyperFootScope old) =>
      floats != old.floats ||
      hides != old.hides ||
      safe != old.safe ||
      !listEquals(layers, old.layers);
}

/// What a phone's page goes under at its foot, where a bar floats over it: it
/// gets fainter towards the screen's edge and is nearly gone there. The page
/// carries it, so that two pages go past each other each with its own. Not
/// exported.
class HyperFootVeil extends StatelessWidget {
  /// Veils [child] where a bar floats over it.
  const HyperFootVeil({
    super.key,
    this.isFirst,
    this.isPlain = false,
    required this.child,
  });

  /// Whether [child] is the first page of a place, or the place with all its
  /// pages: where the bar goes away with the first page, the veil is that
  /// page's, and one that opens over it comes in whole. Null for the only page.
  final bool? isFirst;

  /// Whether a plain page lies over the place's own ground.
  final bool isPlain;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final foot = context.dependOnInheritedWidgetOfExactType<HyperFootScope>();
    final isOn =
        foot != null &&
        foot.floats &&
        (isFirst == null || isFirst == foot.hides);
    // As high as the bar's room, and there as far as the bar is.
    final height = isOn ? MediaQuery.paddingOf(context).bottom : 0.0;
    final shown = isOn ? ((height - foot.safe) / 54).clamp(0.0, 1.0) : 0.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Each in a layer of its own: a page that scrolls leaves the veil as it
        // was painted.
        RepaintBoundary(child: child),
        if (shown > 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: height,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: isPlain
                      ? HyperOffScene(
                          isOff: true,
                          backdrop: null,
                          child: _Veil(layers: foot!.layers, shown: shown),
                        )
                      : _Veil(layers: foot!.layers, shown: shown),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Veil extends StatelessWidget {
  const _Veil({required this.layers, required this.shown});

  final List<HyperStyle?> layers;
  final double shown;

  // One straight line, which begins softly: a bend would be seen as an edge.
  static const _stops = [0.0, 0.12, 0.26, 1.0];
  static const _cover = [0.0, 0.05, 0.2, 0.95];

  LinearGradient _gradient(Color color) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      for (final cover in _cover) color.withValues(alpha: cover * shown),
    ],
    stops: _stops,
  );

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, layers, const {});
    final c = part.colors;
    final onPicture = hyperHasGround(context);
    if (!hyperFootIsGlass(part)) {
      // A solid bar hides what goes under it.
      if (onPicture) return const SizedBox.expand();
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              c.page.withValues(alpha: 0),
              c.page.withValues(alpha: 0.62 * shown),
            ],
          ),
        ),
      );
    }
    if (!onPicture) {
      return DecoratedBox(
        decoration: BoxDecoration(gradient: _gradient(c.page)),
      );
    }
    // The picture itself, so that where the page has ended nothing changes.
    return HyperGroundSlice(fades: _gradient(const Color(0xFF000000)));
  }
}
