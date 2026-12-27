import 'package:flutter/widgets.dart';

import 'surface/face.dart';
import 'surface/surface.dart';
import 'theme/shape.dart';
import 'theme/theme.dart';

// Not exported.

/// What an app on the web draws once before it is needed: a menu on its way
/// down, a dialog over the darkened page, a message, a phone's sheet.
final List<WidgetBuilder> antDrawnAhead = [
  (_) => const _Panel(size: Size(180, 200), opened: 0.9),
  (_) => const _Panel(size: Size(180, 200)),
  (_) => const _Panel(size: Size(520, 240), mask: true),
  (_) => const _Panel(size: Size(200, 40)),
  (_) => const _Sheet(),
];

// A piece that floats, [opened] that far.
class _Panel extends StatelessWidget {
  const _Panel({required this.size, this.opened = 1, this.mask = false});

  final Size size;
  final double opened;

  // Whether the page behind it is dark.
  final bool mask;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    return ColoredBox(
      color: c.mask.withValues(alpha: mask ? null : 0),
      child: Center(
        child: Opacity(
          opacity: opened,
          child: Transform.scale(
            scaleY: opened,
            alignment: Alignment.topCenter,
            child: AntSurface(
              face: AntFace(
                fill: c.elevated,
                radius: theme.corners.lg,
                shadows: AntElevation.floating.shadows(isDark: c.isDark),
              ),
              child: SizedBox.fromSize(size: size, child: const Text('08')),
            ),
          ),
        ),
      ),
    );
  }
}

// Rows on a phone's sheet, one of them pale.
class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    const top = BorderRadius.vertical(top: Radius.circular(8));
    return Align(
      alignment: Alignment.bottomCenter,
      child: AntSurface(
        face: AntFace(fill: c.container, corners: top),
        child: ClipRRect(
          borderRadius: top,
          child: SizedBox(
            height: 240,
            width: double.infinity,
            child: Column(
              children: [
                Text('08', style: theme.textTheme.large),
                Opacity(
                  opacity: 0.4,
                  child: Text('08', style: theme.textTheme.large),
                ),
                Text('08', style: theme.textTheme.small),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
