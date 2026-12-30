import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawLinearGradient;

import '../kept_place.dart';

/// What scrolls away in [child] goes out softly under what stands over it. At
/// its start nothing has gone under, and nothing fades.
class FadesUnder extends StatefulWidget {
  /// [child] fades into [ground] over its first [height].
  const FadesUnder({
    super.key,
    required this.ground,
    this.height = 14,
    required this.child,
  });

  /// The colour of what it goes under.
  final Color ground;
  final double height;
  final Widget child;

  @override
  State<FadesUnder> createState() => _FadesUnderState();
}

class _FadesUnderState extends State<FadesUnder> {
  late final _gone = ValueNotifier<double>(
    (context.leftAt / widget.height).clamp(0, 1),
  );

  @override
  void dispose() {
    _gone.dispose();
    super.dispose();
  }

  bool _scrolled(ScrollMetrics metrics, int depth) {
    if (depth == 0 && metrics.axis == Axis.vertical) {
      final over = metrics.axisDirection == AxisDirection.up
          ? metrics.extentAfter
          : metrics.extentBefore;
      _gone.value = (over / widget.height).clamp(0, 1);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (at) => _scrolled(at.metrics, at.depth),
        // Not a start or an end: a layout may bring those about, where nothing can be
        // built, and they move nothing.
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (at) => _scrolled(at.metrics, at.depth),
          child: widget.child,
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: widget.height,
        child: IgnorePointer(
          child: ValueListenableBuilder(
            valueListenable: _gone,
            builder: (context, gone, _) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: RawLinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    widget.ground.withValues(alpha: (gone * 255).round() / 255),
                    widget.ground.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
