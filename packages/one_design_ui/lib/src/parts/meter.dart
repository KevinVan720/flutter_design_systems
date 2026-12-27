import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'gauge.dart';
import 'slider.dart';

/// How full something is on a known scale: storage, a battery, a password's
/// strength. For work that goes on, use a progress bar.
///
/// With [low], [high] and [optimum] given, a reading that needs a look has the colour of a warning and one
/// that is wrong is red.
///
/// ```dart
/// OneMeter(
///   value: 46,
///   max: 64,
///   high: 56,
///   semanticLabel: 'Storage',
///   semanticValue: '46 of 64 GB',
/// )
/// ```
///
/// {@category Feedback}
class OneMeter extends StatelessWidget {
  /// A meter at [value] between [min] and [max].
  const OneMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : assert(min < max, 'min is not under max');

  /// The reading.
  final double value;

  /// The least it can be.
  final double min;

  /// The most it can be.
  final double max;

  /// Under this the reading is low.
  final double? low;

  /// Over this the reading is high.
  final double? high;

  /// The best reading: it says which end of the scale is the good one.
  final double? optimum;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// The reading for a screen reader; null, its share of the scale.
  final String? semanticValue;

  /// Its look over [OneThemeData.meterStyle]: the accent, the value's bar
  /// ([OneStyle.backgroundColor]) and the least size, whose height is the
  /// bar's.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => RawMeter(
    value: value,
    min: min,
    max: max,
    low: low,
    high: high,
    optimum: optimum,
    semanticLabel: semanticLabel,
    semanticValue: semanticValue,
    builder: (context, d) {
      final layers = [style, OneTheme.of(context).meterStyle];
      final own = OnePart(context, layers, const {});
      final part = d.zone == RawMeterZone.optimum
          ? own
          : OnePart(context, [
              OneStyle(
                backgroundColor: WidgetStatePropertyAll(
                  oneZoneInk(own, d.zone),
                ),
              ),
              ...layers,
            ], const {});
      final height = own.look.minimumSize?.height ?? 9.6;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: own.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: OneSprung(
          value: d.fraction,
          motion: OneMotion.fold,
          builder: (context, fraction, _) =>
              OneValueTrack(part: part, fraction: fraction, thickness: height),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
