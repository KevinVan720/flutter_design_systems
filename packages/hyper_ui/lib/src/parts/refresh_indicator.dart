import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A list that is read again when it is pulled down from its top.
///
/// A ring comes with the pull. It is whole once letting go refreshes the list,
/// and turns until that is done.
///
/// ```dart
/// HyperRefreshIndicator(
///   onRefresh: load,
///   child: ListView(children: rows),
/// )
/// ```
///
/// {@category Containers}
class HyperRefreshIndicator extends StatelessWidget {
  /// [child] refreshed by [onRefresh].
  const HyperRefreshIndicator({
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

  /// Its look over [HyperThemeData.refreshIndicatorStyle]: the ring's
  /// colour and size, as [HyperStyle.iconColor] and [HyperStyle.iconSize].
  final HyperStyle? style;

  static const double _size = 36;

  @override
  Widget build(BuildContext context) => RawRefreshIndicator(
    onRefresh: onRefresh,
    refreshLabel: refreshLabel,
    triggerDistance: 90,
    restExtent: 60,
    indicatorBuilder: (context, details) => SizedBox(
      height: details.extent,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.bottomCenter,
          minHeight: 0,
          maxHeight: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: _piece(
              HyperPart(context, [
                style,
                HyperTheme.of(context).refreshIndicatorStyle,
              ], const {}),
              details,
            ),
          ),
        ),
      ),
    ),
    // A list that fits its page is pulled too.
    child: Builder(
      builder: (context) {
        final lists = ScrollConfiguration.of(context);
        return ScrollConfiguration(
          behavior: lists.copyWith(
            physics: AlwaysScrollableScrollPhysics(
              parent: lists.getScrollPhysics(context),
            ),
          ),
          child: child,
        );
      },
    ),
  );

  Widget _piece(HyperPart part, RawRefreshIndicatorDetails details) {
    final c = part.colors;
    final size = part.look.iconSize ?? 22;
    final ink = part.iconInk(c.inkMuted);
    return SizedBox.square(
      dimension: _size,
      child: Center(
        child: switch (details.mode) {
          RawRefreshIndicatorMode.refresh => HyperTurning(
            color: ink,
            size: size,
          ),
          RawRefreshIndicatorMode.done => HyperIcon(
            HyperIcons.check,
            size: size,
            color: part.iconInk(part.accent),
            applyTextScaling: false,
          ),
          _ => CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(
              ink,
              // Whole once letting go refreshes.
              details.progress.clamp(0.0, 1.0),
            ),
          ),
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('refreshLabel', refreshLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// The ring that turns while the work goes on, as far as the page is pulled.
class _RingPainter extends CustomPainter {
  const _RingPainter(this.color, this.share);

  final Color color;
  final double share;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 20;
    canvas.drawArc(
      Rect.fromCircle(center: size.center(Offset.zero), radius: 9 * unit),
      -math.pi / 2,
      2 * math.pi * share,
      false,
      Paint()
        ..color = color.withValues(alpha: color.a * 0.9)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2 * unit,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      color != old.color || share != old.share;
}
