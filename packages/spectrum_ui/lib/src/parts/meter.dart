import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'progress.dart';
import 'tone.dart';

/// How much of something is used: a disk, a budget. For work on its way take a
/// `SpectrumProgressBar`.
///
/// With [low], [high] and [optimum] it turns orange or red where the value is
/// not as it should be; otherwise it has the colour of [tone].
///
/// ```dart
/// const SpectrumMeter(
///   labelText: 'Storage',
///   value: 0.82,
///   high: 0.8,
///   optimum: 0,
/// )
/// ```
///
/// {@category Feedback}
class SpectrumMeter extends StatelessWidget {
  /// A meter at [value], between [min] and [max].
  const SpectrumMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.labelText,
    this.valueText,
    this.tone = SpectrumTone.informative,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.semanticLabel,
    this.style,
  }) : assert(min < max, 'min is not under max');

  /// How much it is.
  final double value;

  /// The least it can be.
  final double min;

  /// The most it can be.
  final double max;

  /// Under this it is low.
  final double? low;

  /// Over this it is high.
  final double? high;

  /// Where it is best; it says which side of [low] and [high] is good.
  final double? optimum;

  /// Its name, over it.
  final String? labelText;

  /// Its value in words; a percentage when null.
  final String? valueText;

  /// Its colour where the value is as it should be.
  final SpectrumTone tone;

  /// How thick the bar and how large the words are.
  final SpectrumSize size;

  /// Its colour on a picture or a coloured ground.
  final SpectrumStaticColor? staticColor;

  /// What a screen reader calls it, where no [labelText] shows a name.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.meterStyle]: the bar
  /// ([SpectrumStyle.foregroundColor]), the track under it
  /// ([SpectrumStyle.backgroundColor]) and the words' style.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final share = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final words = valueText ?? '${(share * 100).round()}%';
    return RawMeter(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      semanticLabel: labelText ?? semanticLabel,
      semanticValue: words,
      builder: (context, details) {
        final part = SpectrumPart(
          context,
          [style, SpectrumTheme.of(context).meterStyle],
          const {},
          size: size,
        );
        final now = switch (details.zone) {
          RawMeterZone.optimum => tone,
          RawMeterZone.suboptimal => SpectrumTone.notice,
          _ => SpectrumTone.negative,
        };
        return SpectrumBar(
          part: part,
          labelText: labelText,
          valueText: words,
          staticColor: staticColor,
          fill:
              part.look.foregroundColor ??
              staticColor?[900] ??
              now.mark(part.colors),
          fraction: details.fraction,
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('valueText', valueText, defaultValue: null))
      ..add(EnumProperty<SpectrumTone>('tone', tone, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
