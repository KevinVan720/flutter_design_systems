import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart' show WeTrack, weKnob, weKnobRoom, weKnobSize;

/// Where the two knobs of a [WeRangeSlider] stand: its `start` and its
/// `end`.
///
/// {@category Inputs}
typedef WeRangeValues = RawRangeValues;

/// A slider with two knobs, for the part between them, which is green.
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
  /// A slider from the start to the end of [values].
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

  /// Where the two knobs stand.
  final WeRangeValues values;

  /// Called with both as one moves; null turns the slider off.
  final ValueChanged<WeRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// How many steps it has; null: none.
  final int? divisions;

  /// The least room between the two.
  final double minGap;

  /// The first knob's name for a screen reader.
  final String? startLabel;

  /// The second knob's name for a screen reader.
  final String? endLabel;

  /// What a screen reader says for a value.
  final String Function(double value)? semanticFormatterCallback;

  /// Called as a drag begins.
  final ValueChanged<WeRangeValues>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<WeRangeValues>? onChangeEnd;

  /// Its look over [WeThemeData.sliderStyle]: the line's and the knobs'
  /// colours.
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
