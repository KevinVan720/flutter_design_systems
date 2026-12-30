import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart' show OneRingKnob, OneValueTrack;

/// The `start` and the `end` of a [OneRangeSlider].
///
/// {@category Inputs}
typedef OneRangeValues = RawRangeValues;

/// A slider with two knobs, for a range of values.
///
/// ```dart
/// OneRangeSlider(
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
class OneRangeSlider extends StatelessWidget {
  /// A slider with the range [values].
  const OneRangeSlider({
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

  /// The chosen range.
  final OneRangeValues values;

  /// Called with the new range while a knob moves; null disables it.
  final ValueChanged<OneRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps it has; null for none.
  final int? divisions;

  /// The smallest distance between the two values.
  final double minGap;

  /// The name of the first knob for a screen reader.
  final String? startLabel;

  /// The name of the second knob for a screen reader.
  final String? endLabel;

  /// What a screen reader reads for a value.
  final String Function(double value)? semanticFormatterCallback;

  /// Called when a drag starts.
  final ValueChanged<OneRangeValues>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<OneRangeValues>? onChangeEnd;

  /// Its style, over [OneThemeData.sliderStyle]: the colours of the bar and the
  /// knobs.
  final OneStyle? style;

  static const double _knob = 20;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).sliderStyle];
    return SizedBox(
      height: 36,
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
        thumbSize: const Size(_knob, 36),
        trackBuilder: (context, track) => LayoutBuilder(
          builder: (context, box) {
            // The track's box ends at the knobs' middles; the bar goes on to
            // their edges.
            final wide = box.maxWidth + _knob;
            return SizedBox(
              height: 36,
              child: OverflowBox(
                minWidth: wide,
                maxWidth: wide,
                child: OneValueTrack(
                  part: OnePart(context, layers, {
                    if (!track.enabled) WidgetState.disabled,
                  }),
                  start: track.start,
                  fraction: track.end,
                  inset: _knob / 2,
                  thickness: OnePart(context, layers, const {}).feel.track!,
                ),
              ),
            );
          },
        ),
        thumbBuilder: (context, index, states) {
          final part = OnePart(context, layers, {
            ...states,
            if (onChanged == null) WidgetState.disabled,
          });
          return Center(
            child: OneRingKnob(part: part, size: _knob),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OneRangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
