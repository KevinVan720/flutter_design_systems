import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A slider to choose a value between [min] and [max].
///
/// ```dart
/// HologramSlider(value: focus, onChanged: (v) => setState(() => focus = v), semanticLabel: 'Focus time')
/// ```
///
/// {@category Parts}
class HologramSlider extends StatelessWidget {
  /// A slider with this [value].
  const HologramSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(min < max);

  /// The value.
  final double value;

  /// Called with the new value while it moves; null disables it.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps; null allows any value.
  final int? divisions;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader says for a value; null uses the percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.sliderStyle].
  ///
  /// Uses `sideColor` for the track and the knob.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.sliderStyle];
    const knob = 20.0;
    return SizedBox(
      height: 40,
      child: RawSlider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        semanticLabel: semanticLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        thumbSize: const Size(knob, knob),
        trackBuilder: (context, details) {
          final look = RawStyleOf(layers, details.states);
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final quiet = {if (!details.enabled) WidgetState.disabled};
          return LayoutBuilder(
            builder: (context, box) => hologramTrack(
              width: box.maxWidth,
              inset: details.inset,
              knobs: [details.fraction],
              litFrom: 0,
              litTo: details.fraction,
              states: quiet,
              rtl: rtl,
              color: look.sideColor,
              effects: look.effects,
              knob: knob,
            ),
          );
        },
        thumbBuilder: (context, details) {
          final states = details.thumbStates;
          final look = RawStyleOf(layers, states);
          return HologramSurface(
            kind: HologramSurfaceKind.knob,
            states: {
              ...states,
              if (states.contains(WidgetState.dragged)) WidgetState.pressed,
              if (details.enabled) WidgetState.selected,
            },
            color: look.sideColor,
            effects: look.effects,
            radius: knob / 2,
            child: const SizedBox.square(dimension: knob),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1));
  }
}
