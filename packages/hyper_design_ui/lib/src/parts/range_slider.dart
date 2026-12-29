import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'choices.dart' show HyperKnob, hyperKnobOn;
import 'scroll_area.dart' show HyperFocusFrame, hyperGroundColor;
import 'slider.dart' show HyperValueTrack;

/// Where the two knobs of a [HyperRangeSlider] stand: its `start` and its
/// `end`.
///
/// {@category Inputs}
typedef HyperRangeValues = RawRangeValues;

/// A slider with two knobs, for the part between them.
///
/// ```dart
/// HyperRangeSlider(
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
class HyperRangeSlider extends StatelessWidget {
  /// A slider from the start to the end of [values].
  const HyperRangeSlider({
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
  final HyperRangeValues values;

  /// Called with both as one moves; null turns the slider off.
  final ValueChanged<HyperRangeValues>? onChanged;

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
  final ValueChanged<HyperRangeValues>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<HyperRangeValues>? onChangeEnd;

  /// Its look over [HyperThemeData.sliderStyle]: the feel, the bar's and
  /// the knobs' colours.
  final HyperStyle? style;

  // A knob with the colour round it, as thick as the bar.
  static const double _knob = 28;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).sliderStyle];
    return SizedBox(
      height: _knob,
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
        thumbSize: const Size.square(_knob),
        trackBuilder: (context, track) => LayoutBuilder(
          builder: (context, box) {
            // The track's box ends at the knobs' middles; the bar goes on to
            // their edges.
            final wide = box.maxWidth + _knob;
            return SizedBox(
              height: _knob,
              child: OverflowBox(
                minWidth: wide,
                maxWidth: wide,
                child: HyperValueTrack(
                  part: HyperPart(context, layers, {
                    if (!track.enabled) WidgetState.disabled,
                  }),
                  start: track.start,
                  fraction: track.end,
                  inset: _knob / 2,
                  thickness: _knob,
                  steps: divisions,
                ),
              ),
            );
          },
        ),
        thumbBuilder: (context, index, states) {
          final part = HyperPart(context, layers, {
            ...states,
            if (onChanged == null) WidgetState.disabled,
          });
          return HyperFocusFrame(
            part: part,
            radius: _knob / 2,
            gap: 2.5,
            // Over the bar, which has the accent's own colour.
            color: part.colors.ink.withValues(alpha: 1),
            halo: hyperGroundColor(part),
            child: Center(
              child: HyperKnob(
                grown:
                    !part.isDisabled &&
                    (part.isOver || states.contains(WidgetState.dragged)),
                color: (part.look.iconColor ?? hyperKnobOn(part)).withValues(
                  alpha: part.isDisabled ? 0.8 : 1,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HyperRangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
