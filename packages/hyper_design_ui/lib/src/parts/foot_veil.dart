import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawLinearGradient;

import '../face/scene.dart';
import '../theme/style.dart';
import 'common.dart';

/// Tells the pages of a scaffold what is at the bottom of the window.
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

  /// Whether a bar is above the page there, as on a phone.
  final bool floats;

  /// Whether the bar goes away when a page is opened.
  final bool hides;

  /// The space that the screen itself needs at the bottom.
  final double safe;

  /// The styles of the bar.
  final List<HyperStyle?> layers;

  @override
  bool updateShouldNotify(HyperFootScope old) =>
      floats != old.floats ||
      hides != old.hides ||
      safe != old.safe ||
      !listEquals(layers, old.layers);
}

/// Fades out the bottom of a page behind the bar of a phone.
class HyperFootVeil extends StatelessWidget {
  /// Fades out [child] where a bar is above it.
  const HyperFootVeil({
    super.key,
    this.isFirst,
    this.isPlain = false,
    required this.child,
  });

  /// Whether [child] is the first page of a destination; null if it is the only
  /// page.
  final bool? isFirst;

  /// Whether a plain page is above the backdrop of the destination.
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

  LinearGradient _gradient(Color color) => RawLinearGradient(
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
          gradient: RawLinearGradient(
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
