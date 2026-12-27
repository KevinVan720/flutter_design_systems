import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'progress.dart';

/// A list that is read again when it is pulled down from its top.
///
/// The round piece that comes with the pull turns its arrow round once letting
/// go refreshes the list, and dots run in it until that is done.
///
/// ```dart
/// SpectrumRefreshIndicator(
///   onRefresh: load,
///   child: ListView(children: rows),
/// )
/// ```
///
/// {@category Containers}
class SpectrumRefreshIndicator extends StatelessWidget {
  /// [child] refreshed by [onRefresh].
  const SpectrumRefreshIndicator({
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

  /// Its look over [SpectrumThemeData.refreshIndicatorStyle]: the round piece's
  /// face and its icon.
  final SpectrumStyle? style;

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
              SpectrumPart(context, [
                style,
                SpectrumTheme.of(context).refreshIndicatorStyle,
              ], const {}),
              details,
            ),
          ),
        ),
      ),
    ),
    child: child,
  );

  Widget _piece(SpectrumPart part, RawRefreshIndicatorDetails details) {
    final c = part.colors;
    final armed = details.mode == RawRefreshIndicatorMode.armed;
    final size = part.look.iconSize ?? 17;
    return SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: c.layer2,
          radius: _size / 2,
          elevation: SpectrumElevation.emphasized,
        ),
      ),
      child: SizedBox.square(
        dimension: _size,
        child: Center(
          child: switch (details.mode) {
            RawRefreshIndicatorMode.refresh => SpectrumProgressCircle(
              size: SpectrumSize.s,
              dimension: size,
            ),
            RawRefreshIndicatorMode.done => SpectrumIcon(
              SpectrumIcons.checkmark,
              size: size,
              color: part.iconInk(c.body),
              applyTextScaling: false,
            ),
            _ => Transform.rotate(
              // It has turned round once letting go refreshes.
              angle: math.pi * details.progress.clamp(0.0, 1.0),
              child: RotatedBox(
                quarterTurns: 1,
                child: SpectrumMark(
                  SpectrumMarks.arrow100,
                  width: size * 0.65,
                  color: part.iconInk(armed ? c.body : c.subdued),
                ),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
