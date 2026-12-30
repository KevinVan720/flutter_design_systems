import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A slider: a thin grey track, its value lit behind a white knob.
///
/// ```dart
/// AuroraSlider(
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
class AuroraSlider extends StatelessWidget {
  /// A slider at [value], from [min] to [max].
  const AuroraSlider({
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

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader says for a value; its share of the whole when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value as a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value as it ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [AuroraThemeData.sliderStyle]: the light, the value's bar
  /// ([AuroraStyle.backgroundColor]) and the knob ([AuroraStyle.iconColor]).
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).sliderStyle];
    final shown = label;
    return SizedBox(
      height: 28,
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
        thumbSize: const Size(20, 28),
        trackBuilder: (context, details) => AuroraValueTrack(
          part: AuroraPart(context, layers, {
            if (!details.enabled) WidgetState.disabled,
          }),
          fraction: details.fraction,
          inset: details.inset,
        ),
        thumbBuilder: (context, details) => auroraKnob(
          context,
          AuroraPart(context, layers, {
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// The value over the knob, in the ink so that it stands out from the page.
class _Readout extends StatelessWidget {
  const _Readout(this.words);

  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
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
              color: theme.colors.onInk,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// A thin track with its value on it, lit toward the value's end: a slider's
/// and a progress bar's.
class AuroraValueTrack extends StatelessWidget {
  /// A track with [fraction] of it full.
  const AuroraValueTrack({
    super.key,
    required this.part,
    required this.fraction,
    this.start = 0,
    this.inset = 0,
    this.thickness = 4,
  });

  /// The part it belongs to.
  final AuroraPart part;

  /// Where the value ends, 0 to 1.
  final double fraction;

  /// Where it begins, 0 to 1.
  final double start;

  /// How far the ends of the travel stand from the track's ends.
  final double inset;

  /// How thick it is.
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    AuroraSurface piece(Color fill, {AuroraFlare? flare}) => AuroraSurface(
      face: AuroraFace(
        fill: fill,
        hairline: 0,
        radius: thickness / 2,
        reach: 0,
        flare: flare,
        opacity: part.isDisabled ? 0.5 : 1,
      ),
      effects: part.effects,
      child: const SizedBox.expand(),
    );
    return Center(
      child: SizedBox(
        height: thickness,
        child: Stack(
          fit: StackFit.expand,
          children: [
            piece(c.track),
            CustomSingleChildLayout(
              delegate: _ValueLayout(
                start: start,
                end: fraction,
                inset: inset,
                direction: part.direction,
              ),
              child: piece(
                part.look.backgroundColor ?? (part.isPlain ? c.ink : c.value),
                flare: part.isPlain || part.isDisabled
                    ? null
                    : const AuroraFlare.behindEnd(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueLayout extends SingleChildLayoutDelegate {
  const _ValueLayout({
    required this.start,
    required this.end,
    required this.inset,
    required this.direction,
  });

  final double start, end, inset;
  final TextDirection direction;

  double _at(double share, double width) => inset + (width - 2 * inset) * share;

  double _from(double width) => start <= 0 ? 0 : _at(start, width);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final w = constraints.maxWidth;
    return BoxConstraints.tightFor(
      width: (_at(end, w) - _from(w)).clamp(0.0, w),
      height: constraints.maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final from = _from(size.width);
    return Offset(
      direction == TextDirection.ltr
          ? from
          : size.width - from - childSize.width,
      0,
    );
  }

  @override
  bool shouldRelayout(_ValueLayout old) =>
      old.start != start ||
      old.end != end ||
      old.inset != inset ||
      old.direction != direction;
}

/// The knob of a slider. Not exported.
Widget auroraKnob(BuildContext context, AuroraPart part) {
  final c = part.colors;
  final grown =
      !part.isDisabled &&
      (part.isOver || part.states.contains(WidgetState.dragged));
  return Center(
    child: AnimatedScale(
      scale: grown ? 1.1 : 1,
      duration: RawMotionScope.of(context) == RawMotionMode.full
          ? const Duration(milliseconds: 120)
          : Duration.zero,
      child: AuroraSurface(
        face: AuroraFace(
          // It stands over its bar: off, it is greyer, never half there.
          fill: part.isDisabled ? c.knob : part.look.iconColor ?? c.ink,
          hairline: 0,
          radius: 10,
          reach: 0,
          lift: 3,
          line: part.isFocused && !part.isDisabled ? 1 : 0,
        ),
        effects: part.effects,
        child: const SizedBox.square(dimension: 20),
      ),
    ),
  );
}
