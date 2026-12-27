import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'progress.dart' show NothingSpinner;

/// A list that is read again when it is pulled down from its top.
///
/// The round piece that comes with the pull turns its arrow round once letting
/// go refreshes the list, and dots run in it until that is done.
///
/// ```dart
/// NothingRefreshIndicator(
///   onRefresh: load,
///   child: ListView(children: rows),
/// )
/// ```
///
/// {@category Containers}
class NothingRefreshIndicator extends StatelessWidget {
  /// [child] refreshed by [onRefresh].
  const NothingRefreshIndicator({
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

  /// Its look over [NothingThemeData.refreshIndicatorStyle]: the round piece's
  /// face and its icon.
  final NothingStyle? style;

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
              NothingPart(context, [
                style,
                NothingTheme.of(context).refreshIndicatorStyle,
              ], const {}),
              details,
            ),
          ),
        ),
      ),
    ),
    child: child,
  );

  Widget _piece(NothingPart part, RawRefreshIndicatorDetails details) {
    final c = part.colors;
    final armed = details.mode == RawRefreshIndicatorMode.armed;
    final size = part.look.iconSize ?? 17;
    return NothingSurface(
      face: part.face(NothingFace(fill: c.disc, radius: _size / 2)),
      child: SizedBox.square(
        dimension: _size,
        child: Center(
          child: switch (details.mode) {
            RawRefreshIndicatorMode.refresh => NothingSpinner(size: size),
            RawRefreshIndicatorMode.done => NothingIcon(
              NothingIcons.check,
              size: size,
              color: part.iconInk(c.ink),
              applyTextScaling: false,
            ),
            _ => Transform.rotate(
              // It has turned round once letting go refreshes.
              angle: math.pi * details.progress.clamp(0.0, 1.0),
              child: NothingIcon(
                NothingIcons.arrowDown,
                size: size,
                color: part.iconInk(armed ? c.ink : c.inkMuted),
                applyTextScaling: false,
              ),
            ),
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('refreshLabel', refreshLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
