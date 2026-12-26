import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart'
    show NothingValueTrack, nothingDot, nothingDotSize, nothingKnob;

/// Where the two knobs of a [NothingRangeSlider] stand: its `start` and its
/// `end`.
///
/// {@category Inputs}
typedef NothingRangeValues = RawRangeValues;

/// A slider with two knobs, for the part between them: a thin line, or with
/// [divisions] a thick bar with a dot at every step.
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
  /// A slider from the start to the end of [values].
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

  /// Where the two knobs stand.
  final NothingRangeValues values;

  /// Called with both as one moves; null turns the slider off.
  final ValueChanged<NothingRangeValues>? onChanged;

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
  final ValueChanged<NothingRangeValues>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<NothingRangeValues>? onChangeEnd;

  /// Its look over [NothingThemeData.sliderStyle]: the bar's and the knobs'
  /// colours.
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
