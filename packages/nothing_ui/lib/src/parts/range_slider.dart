import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart'
    show NothingValueTrack, nothingDot, nothingDotSize, nothingKnob;

/// The `start` and the `end` of a [NothingRangeSlider].
///
/// {@category Inputs}
typedef NothingRangeValues = RawRangeValues;

/// A slider with two knobs, for a range of values.
///
/// ```dart
/// NothingRangeSlider(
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
class NothingRangeSlider extends StatelessWidget {
  /// A slider with the range [values].
  const NothingRangeSlider({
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
  final NothingRangeValues values;

  /// Called with the new range while a knob moves; null disables it.
  final ValueChanged<NothingRangeValues>? onChanged;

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
  final ValueChanged<NothingRangeValues>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<NothingRangeValues>? onChangeEnd;

  /// Its style, over [NothingThemeData.sliderStyle]: the colours of the bar and
  /// the knobs.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).sliderStyle];
    final thin = divisions == null;
    // How wide the room for a knob is.
    final knob = thin ? nothingDotSize : 16.0;
    final height = thin ? 28.0 : 44.0;
    return SizedBox(
      height: height,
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
        thumbSize: Size(knob, height),
        trackBuilder: (context, track) => LayoutBuilder(
          builder: (context, box) {
            // The track's box ends at the knobs' middles; the bar goes on to
            // their edges.
            final wide = box.maxWidth + knob;
            return SizedBox(
              height: height,
              child: OverflowBox(
                minWidth: wide,
                maxWidth: wide,
                child: NothingValueTrack(
                  part: NothingPart(context, layers, {
                    if (!track.enabled) WidgetState.disabled,
                  }),
                  start: track.start,
                  fraction: track.end,
                  inset: knob / 2,
                  thin: thin,
                  divisions: divisions,
                ),
              ),
            );
          },
        ),
        thumbBuilder: (context, index, states) =>
            (thin ? nothingDot : nothingKnob)(
              context,
              NothingPart(context, layers, {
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
      ..add(DiagnosticsProperty<NothingRangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
