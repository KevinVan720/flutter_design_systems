import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show backlitChosenLamp;
import 'common.dart';

/// A list that is read again when it is pulled down from its top.
///
/// The round piece that comes with the pull is lit once letting go refreshes
/// the list, and the light runs round it until that is done.
///
/// ```dart
/// BacklitRefreshIndicator(
///   onRefresh: load,
///   child: ListView(children: rows),
/// )
/// ```
///
/// {@category Containers}
class BacklitRefreshIndicator extends StatelessWidget {
  /// [child] refreshed by [onRefresh].
  const BacklitRefreshIndicator({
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

  /// Its look over [BacklitThemeData.refreshIndicatorStyle]: the round piece's
  /// face, its light and its icon.
  final BacklitStyle? style;

  static const double _size = 40;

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
              BacklitPart(context, [
                style,
                BacklitTheme.of(context).refreshIndicatorStyle,
              ], const {}),
              details,
            ),
          ),
        ),
      ),
    ),
    child: child,
  );

  Widget _piece(BacklitPart part, RawRefreshIndicatorDetails details) {
    final c = part.colors;
    final armed = details.mode == RawRefreshIndicatorMode.armed;
    final size = part.look.iconSize ?? 17;
    return BacklitSurface(
      effects: part.effects,
      busy: details.mode == RawRefreshIndicatorMode.refresh,
      face: part.face(
        BacklitFace(
          fill: c.raised,
          radius: _size / 2,
          gap: 8,
          touch: 0,
          lamp: armed && !part.isPlain ? backlitChosenLamp : null,
          edge: armed && part.isPlain ? c.ink : null,
        ),
      ),
      child: SizedBox.square(
        dimension: _size,
        child: Center(
          child: switch (details.mode) {
            RawRefreshIndicatorMode.refresh => null,
            RawRefreshIndicatorMode.done => BacklitIcon(
              BacklitIcons.check,
              size: size,
              color: part.iconInk(c.ink),
              applyTextScaling: false,
            ),
            _ => Transform.rotate(
              // It has turned round once letting go refreshes.
              angle: math.pi * details.progress.clamp(0.0, 1.0),
              child: BacklitIcon(
                BacklitIcons.arrowDown,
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
