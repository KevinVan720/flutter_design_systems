import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart' show BacklitGroove, backlitKnob;

/// Where the two knobs of a [BacklitRangeSlider] stand: its `start` and its
/// `end`.
///
/// {@category Inputs}
typedef BacklitRangeValues = RawRangeValues;

/// A slider with two knobs, for the part between them.
///
/// ```dart
/// BacklitRangeSlider(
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
class BacklitRangeSlider extends StatelessWidget {
  /// A slider from the start to the end of [values].
  const BacklitRangeSlider({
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
  final BacklitRangeValues values;

  /// Called with both as one moves; null turns the slider off.
  final ValueChanged<BacklitRangeValues>? onChanged;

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
  final ValueChanged<BacklitRangeValues>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<BacklitRangeValues>? onChangeEnd;

  /// Its look over [BacklitThemeData.sliderStyle]: the light, the bar's and the
  /// knobs' colours.
  final BacklitStyle? style;

  static const double _knob = 24;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).sliderStyle];
    return SizedBox(
      height: 32,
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
        thumbSize: const Size(_knob, 32),
        trackBuilder: (context, track) => LayoutBuilder(
          builder: (context, box) {
            // The track's box ends at the knobs' middles; the bar goes on to
            // their edges.
            final wide = box.maxWidth + _knob;
            return SizedBox(
              height: 32,
              child: OverflowBox(
                minWidth: wide,
                maxWidth: wide,
                child: BacklitGroove(
                  part: BacklitPart(context, layers, {
                    if (!track.enabled) WidgetState.disabled,
                  }),
                  start: track.start,
                  fraction: track.end,
                  inset: _knob / 2,
                  thickness: 12,
                  follows: true,
                ),
              ),
            );
          },
        ),
        thumbBuilder: (context, index, states) => backlitKnob(
          context,
          BacklitPart(context, layers, {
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
      ..add(DiagnosticsProperty<BacklitRangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
