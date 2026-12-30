import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart' show HyperKnob, hyperKnobOn;
import 'common.dart';

/// A slider for choosing a value. With a few [divisions] it has a dot for each
/// step.
///
/// ```dart
/// HyperSlider(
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
class HyperSlider extends StatelessWidget {
  /// A slider with [value], between [min] and [max].
  const HyperSlider({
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

  /// The value.
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps it has; null for none.
  final int? divisions;

  /// The text above the knob while it moves, such as the value.
  final String? label;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader reads for a value; null reads it in percent.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [HyperThemeData.sliderStyle]: the bar
  /// ([HyperStyle.backgroundColor]) and the knob ([HyperStyle.iconColor]).
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).sliderStyle];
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
        thumbSize: const Size(28, 28),
        trackBuilder: (context, details) {
          final part = HyperPart(context, layers, details.states);
          return HyperValueTrack(
            part: part,
            fraction: details.fraction,
            inset: details.inset,
            thickness: 28,
            steps: divisions,
          );
        },
        thumbBuilder: (context, details) {
          final part = HyperPart(context, layers, {
            ...details.states,
            ...details.thumbStates,
          });
          return Center(
            child: HyperKnob(
              grown:
                  !part.isDisabled &&
                  (part.isOver || details.states.contains(WidgetState.dragged)),
              color: (part.look.iconColor ?? hyperKnobOn(part)).withValues(
                alpha: part.isDisabled ? 0.8 : 1,
              ),
            ),
          );
        },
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// The value over the knob, on a small white piece with a shadow.
class _Readout extends StatelessWidget {
  const _Readout(this.words);

  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: HyperSurface(
        face: HyperFace(
          fill: theme.colors.menu,
          material: HyperMaterial.glass,
          radius: 12,
          smooth: HyperFace.soft,
          lift: HyperLift.low,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            words,
            style: theme.textTheme.control.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// The bar of a slider or of a progress bar.
class HyperValueTrack extends StatelessWidget {
  /// A bar that is filled up to [fraction].
  const HyperValueTrack({
    super.key,
    required this.part,
    required this.fraction,
    this.start = 0,
    this.inset = 0,
    this.thickness = 6,
    this.steps,
  });

  /// The component it belongs to.
  final HyperPart part;

  /// Where the value ends, from 0 to 1.
  final double fraction;

  /// Where the value starts, from 0 to 1.
  final double start;

  /// How far from the ends of the bar the value can start and end.
  final double inset;

  /// Its height.
  final double thickness;

  /// How many steps there are, each with a dot; null for none.
  final int? steps;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final given = part.look.borderRadius?.resolve(part.direction).topLeft.x;
    final radius = given ?? (part.feel.corners == 0 ? 0 : thickness / 2);
    final fill = part.look.backgroundColor ?? part.accent;
    final own = steps;
    return Center(
      child: SizedBox(
        height: thickness,
        child: HyperSurface(
          states: {if (part.isFocused) WidgetState.focused},
          feel: part.feel,
          washes: false,
          face: HyperFace(
            fill: part.ground.trackColor(c),
            radius: radius,
            line: part.isFocused ? 1 : 0,
            edge: part.isStrong ? c.rule : null,
            edgeWidth: part.isStrong ? 1 : 0,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (own != null && own <= 20)
                CustomPaint(painter: _Dots(own, inset, c.fade(part.accent))),
              CustomSingleChildLayout(
                delegate: _ValueLayout(
                  start: start,
                  end: fraction,
                  inset: inset,
                  direction: part.direction,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: part.isDisabled ? c.fade(fill) : fill,
                    borderRadius: BorderRadius.circular(radius),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends CustomPainter {
  const _Dots(this.steps, this.inset, this.color);

  final int steps;
  final double inset;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var i = 0; i <= steps; i++) {
      canvas.drawCircle(
        Offset(inset + (size.width - 2 * inset) * i / steps, size.height / 2),
        2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Dots old) =>
      steps != old.steps || inset != old.inset || color != old.color;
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

  // As far before the first value as past the second.
  double _from(double width) =>
      start <= 0 ? 0 : math.max(0, _at(start, width) - inset);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final w = constraints.maxWidth;
    return BoxConstraints.tightFor(
      // As far past the value as the knob reaches, so that it lies inside.
      width: (_at(end, w) + inset - _from(w)).clamp(0.0, w),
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
