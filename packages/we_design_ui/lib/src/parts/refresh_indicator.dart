import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ring.dart';

/// A list that is read again when it is pulled down from its top.
///
/// A thin ring comes with the pull, whole once letting go refreshes the list, and
/// turns until that is done.
///
/// ```dart
/// WeRefreshIndicator(
///   onRefresh: load,
///   child: ListView(children: rows),
/// )
/// ```
///
/// {@category Containers}
class WeRefreshIndicator extends StatefulWidget {
  /// [child] refreshed by [onRefresh].
  const WeRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
    this.style,
  });

  /// Reads the list again; it is busy until this completes.
  final Future<void> Function() onRefresh;

  /// The scrolling list.
  final Widget child;

  /// What a screen reader calls the action that refreshes it.
  final String? refreshLabel;

  /// Its look over [WeThemeData.refreshIndicatorStyle]: the ring's colour
  /// ([WeStyle.iconColor]) and its size.
  final WeStyle? style;

  @override
  State<WeRefreshIndicator> createState() => _WeRefreshIndicatorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('refreshLabel', refreshLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeRefreshIndicatorState extends State<WeRefreshIndicator> {
  // How far the list stands down for the ring. One that is pulled past its top,
  // as on iOS, has come down by itself.
  final ValueNotifier<double> _shift = ValueNotifier(0);
  double _extent = 0;
  double _pulled = 0;

  @override
  void dispose() {
    _shift.dispose();
    super.dispose();
  }

  void _tell(double extent) {
    _extent = extent;
    _shift.value = math.max(0, _extent - _pulled);
  }

  bool _scrolls(ScrollNotification note) {
    final at = note.metrics;
    if (note.depth == 0 && at.axis == Axis.vertical) {
      _pulled = math.max(0, at.minScrollExtent - at.pixels);
      _shift.value = math.max(0, _extent - _pulled);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => RawRefreshIndicator(
    onRefresh: widget.onRefresh,
    refreshLabel: widget.refreshLabel,
    triggerDistance: 90,
    restExtent: 60,
    indicatorBuilder: (context, details) => _Tells(
      extent: details.extent,
      to: _tell,
      child: SizedBox(
        height: details.extent,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: 0,
            maxHeight: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: _piece(
                WePart(context, [
                  widget.style,
                  WeTheme.of(context).refreshIndicatorStyle,
                ], const {}),
                details,
              ),
            ),
          ),
        ),
      ),
    ),
    child: NotificationListener<ScrollNotification>(
      onNotification: _scrolls,
      child: Flow(delegate: _Down(_shift), children: [widget.child]),
    ),
  );

  Widget _piece(WePart part, RawRefreshIndicatorDetails details) {
    final size = part.look.iconSize ?? 20;
    if (details.mode == RawRefreshIndicatorMode.done) {
      return WeIcon(
        WeIcons.done,
        size: size,
        color: part.iconInk(part.colors.inkMuted),
        applyTextScaling: false,
      );
    }
    final works = details.mode == RawRefreshIndicatorMode.refresh;
    return Opacity(
      opacity: works ? 1 : details.progress.clamp(0.0, 1.0),
      child: TickerMode(
        enabled: works,
        child: WeRing(size: size, color: part.iconInk(part.colors.inkMuted)),
      ),
    );
  }
}

// Says how far down the ring reaches.
class _Tells extends StatefulWidget {
  const _Tells({required this.extent, required this.to, required this.child});

  final double extent;
  final ValueChanged<double> to;
  final Widget child;

  @override
  State<_Tells> createState() => _TellsState();
}

class _TellsState extends State<_Tells> {
  @override
  void initState() {
    super.initState();
    widget.to(widget.extent);
  }

  @override
  void didUpdateWidget(_Tells old) {
    super.didUpdateWidget(old);
    widget.to(widget.extent);
  }

  @override
  void dispose() {
    widget.to(0);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Down extends FlowDelegate {
  _Down(this.shift) : super(repaint: shift);

  final ValueNotifier<double> shift;

  @override
  void paintChildren(FlowPaintingContext context) => context.paintChild(
    0,
    transform: Matrix4.translationValues(0, shift.value, 0),
  );

  @override
  bool shouldRepaint(_Down old) => shift != old.shift;
}
