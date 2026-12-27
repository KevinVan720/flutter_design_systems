import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

/// A page's way back, the same in every edition: the phone's back key and, on
/// an iPhone, a swipe from the screen's start edge.
///
/// A task or a project on a page of its own goes under the finger, as its
/// route has it. With [asks], something not saved, the page stays, and the end
/// of the swipe asks first ([onBack]). Beside its list, in a wide window, there
/// is no page to leave: back clears the pane.
class StintBack extends StatelessWidget {
  /// The way back from a task or a project.
  const StintBack({
    super.key,
    this.asks = false,
    required this.onBack,
    required this.child,
  }) : _place = false;

  /// The way back from a place that a phone opens from another one: no page
  /// lies under it, so the end of the swipe goes back at once, as any change
  /// of place does.
  const StintBack.place({super.key, required this.onBack, required this.child})
    : asks = false,
      _place = true;

  /// Whether leaving asks first.
  final bool asks;

  /// Goes back, or asks first.
  final VoidCallback onBack;

  /// The page.
  final Widget child;

  final bool _place;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    final pushed = !_place && route != null && !route.isFirst;
    final page = PopScope<Object?>(
      canPop: pushed && !asks,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) onBack();
      },
      child: child,
    );
    // The same widgets with something to save and with nothing, so the page
    // keeps its state.
    return (pushed || _place) &&
            RawPlatformScope.of(context) == TargetPlatform.iOS
        ? _EdgeSwipe(onSwipe: _place || asks ? onBack : null, child: page)
        : page;
  }
}

/// Calls [onSwipe] as a finger that came in at the screen's start edge is let
/// go most of the way over, or flung.
class _EdgeSwipe extends StatefulWidget {
  const _EdgeSwipe({required this.onSwipe, required this.child});

  final VoidCallback? onSwipe;
  final Widget child;

  @override
  State<_EdgeSwipe> createState() => _EdgeSwipeState();
}

class _EdgeSwipeState extends State<_EdgeSwipe> {
  // As wide as an iPhone's own.
  static const double _edge = 20;

  double _way = 0;

  @override
  Widget build(BuildContext context) {
    final sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final swipe = widget.onSwipe;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: _edge,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            supportedDevices: const {
              PointerDeviceKind.touch,
              PointerDeviceKind.stylus,
            },
            onHorizontalDragStart: swipe == null ? null : (_) => _way = 0,
            onHorizontalDragUpdate: swipe == null
                ? null
                : (d) => _way += d.delta.dx * sign,
            onHorizontalDragEnd: swipe == null
                ? null
                : (d) {
                    final speed = d.velocity.pixelsPerSecond.dx * sign;
                    final far = _way > MediaQuery.sizeOf(context).width / 2;
                    if (speed > 300 || far && speed > -300) swipe();
                  },
          ),
        ),
      ],
    );
  }
}
