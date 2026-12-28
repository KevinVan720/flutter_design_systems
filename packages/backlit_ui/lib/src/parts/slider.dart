import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/lamps.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A slider: a groove in the wall, full of light up to a dark knob.
///
/// ```dart
/// BacklitSlider(
///   value: hours,
///   max: 12,
///   divisions: 12,
///   label: '${hours.round()} h',
///   semanticLabel: 'Hours a day',
///   onChanged: (value) => setState(() => hours = value),
/// )
/// ```
///
/// {@category Inputs}
class BacklitSlider extends StatelessWidget {
  /// A slider at [value], from [min] to [max].
  const BacklitSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(min < max, 'min is below max');

  /// Where it stands.
  final double value;

  /// Called with each value a drag or a key asks for; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps it moves in; any value when null.
  final int? divisions;

  /// The value in words, over the knob while it moves.
  final String? label;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// What a screen reader says for a value; its share of the whole when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value as a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value as it ends.
  final ValueChanged<double>? onChangeEnd;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.sliderStyle]: the light, the groove
  /// ([BacklitStyle.backgroundColor]) and the knob ([BacklitStyle.iconColor]).
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).sliderStyle];
    final shown = label;
    return SizedBox(
      height: 30,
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
        statesController: statesController,
        thumbSize: const Size(24, 30),
        trackBuilder: (context, details) => BacklitGroove(
          part: BacklitPart(context, layers, {
            if (!details.enabled) WidgetState.disabled,
          }),
          fraction: details.fraction,
          inset: details.inset,
          thickness: 12,
          follows: true,
        ),
        thumbBuilder: (context, details) => backlitKnob(
          context,
          BacklitPart(context, layers, {
            ...details.states,
            ...details.thumbStates,
            if (!details.enabled) WidgetState.disabled,
          }),
        ),
        valueIndicatorBuilder: shown == null
            ? null
            : (context, details) => _Readout(shown),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// The value over the knob, in the ink so that it stands out from the page.
class _Readout extends StatelessWidget {
  const _Readout(this.words);

  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.ink,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          child: Text(
            words,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.wall,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// A groove full of light up to its value: a slider's and a progress bar's.
class BacklitGroove extends StatelessWidget {
  /// A groove with [fraction] of it full.
  const BacklitGroove({
    super.key,
    required this.part,
    required this.fraction,
    this.start = 0,
    this.inset = 0,
    this.thickness = 8,
    this.follows = false,
    this.lamps,
    this.ink,
  });

  /// The part it belongs to.
  final BacklitPart part;

  /// Where the value ends, 0 to 1.
  final double fraction;

  /// Where it begins, 0 to 1.
  final double start;

  /// How far the ends of the travel stand from the groove's ends.
  final double inset;

  /// How wide it is across.
  final double thickness;

  /// Whether the value keeps up with a finger.
  final bool follows;

  /// The light in it; null for the theme's own.
  final BacklitLamps? lamps;

  /// The colour it is full of without light; null for the theme's own.
  final Color? ink;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      height: thickness,
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth;
          final at = inset + (wide - 2 * inset) * fraction;
          final level = wide <= 0 || fraction <= 0 && inset == 0
              ? 0.0
              : (at / wide).clamp(0.0, 1.0);
          final from = start <= 0 ? 0.0 : inset + (wide - 2 * inset) * start;
          final groove = BacklitSurface(
            face: part
                .face(
                  BacklitFace.opening(
                    fill: part.colors.open,
                    radius: thickness / 2,
                    touch: 0,
                    level: from > 0 ? 0 : level,
                    follows: follows,
                    lamps: lamps,
                    value: ink,
                  ),
                )
                .copyWith(line: 0),
            effects: part.effects,
            child: const SizedBox.expand(),
          );
          if (from <= 0) return groove;
          return Stack(
            children: [
              Positioned.fill(child: groove),
              PositionedDirectional(
                start: from,
                width: math.max(0, at - from),
                top: 0,
                bottom: 0,
                child: BacklitSurface(
                  face: part
                      .face(
                        BacklitFace.opening(
                          fill: part.colors.open,
                          radius: thickness / 2,
                          touch: 0,
                          level: 1,
                          follows: follows,
                        ),
                      )
                      .copyWith(line: 0),
                  effects: part.effects,
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// The knob of a slider: the darkest thing on its line, with a lamp behind it;
/// a finger or a pointer that holds it pushes it to the wall. Not exported.
Widget backlitKnob(BuildContext context, BacklitPart part) {
  final c = part.colors;
  final held = part.states.contains(WidgetState.dragged) || part.isPressed;
  return Center(
    child: BacklitSurface(
      states: {
        ...part.states,
        if (held && !part.isDisabled) WidgetState.pressed,
      },
      face: BacklitFace(
        // It stands over its groove: off, it is duller, never half there.
        fill: part.isDisabled
            ? Color.lerp(c.knob, c.wall, 0.4)!
            : part.look.iconColor ?? part.eclipse,
        radius: 12,
        gap: 7,
        line: part.isFocused && !part.isDisabled ? 1 : 0,
        lamp: part.isPlain || part.isDisabled ? null : backlitChosenLamp,
        edge: part.isPlain && !part.isDisabled ? c.ink : null,
      ),
      effects: part.effects,
      child: const SizedBox.square(dimension: 24),
    ),
  );
}
