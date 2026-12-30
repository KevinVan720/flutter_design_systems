import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart' show WeTrack, weKnob, weKnobRoom, weKnobSize;

/// The values of a [WeRangeSlider], from `start` to `end`.
///
/// {@category Inputs}
typedef WeRangeValues = RawRangeValues;

/// A slider with two handles, to select a range such as a price.
///
/// ```dart
/// WeRangeSlider(
///   values: hours,
///   max: 24,
///   divisions: 24,
///   startLabel: 'From',
///   endLabel: 'To',
///   onChanged: (next) => setState(() => hours = next),
/// )
/// ```
///
/// {@category Inputs}
class WeRangeSlider extends StatelessWidget {
  /// A slider with [values].
  const WeRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  }) : assert(min < max, 'min is below max');

  /// The start and the end of the range.
  final WeRangeValues values;

  /// Called with the new range while a handle moves; null disables it.
  final ValueChanged<WeRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; null for none.
  final int? divisions;

  /// The least distance between the two values.
  final double minGap;

  /// The name of the first handle for a screen reader.
  final String? startLabel;

  /// The name of the second handle for a screen reader.
  final String? endLabel;

  /// Returns what a screen reader says for a value.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value when a drag starts.
  final ValueChanged<WeRangeValues>? onChangeStart;

  /// Called with the value when a drag ends.
  final ValueChanged<WeRangeValues>? onChangeEnd;

  /// Its style, over [WeThemeData.sliderStyle]. `backgroundColor` is for the
  /// filled part and `iconColor` for the handles.
  ///
  /// Uses only these.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).sliderStyle];
    return SizedBox(
      height: weKnobRoom,
      child: RawRangeSlider(
        values: values,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        minGap: minGap,
        startLabel: startLabel,
        endLabel: endLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        thumbSize: const Size(weKnobSize, weKnobRoom),
        // The track ends at the knobs' middles.
        trackBuilder: (context, track) => SizedBox(
          height: weKnobRoom,
          child: WeTrack(
            part: WePart(context, layers, {
              if (!track.enabled) WidgetState.disabled,
            }),
            start: track.start,
            end: track.end,
          ),
        ),
        thumbBuilder: (context, index, states) => weKnob(
          WePart(context, layers, {
            ...states,
            if (onChanged == null) WidgetState.disabled,
          }),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<WeRangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
