import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/knob.dart';
import '../../parts/styled.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart' show RawRangeValues;

/// A slider with two knobs for a range.
///
/// Each knob is a Tab stop. The arrow keys move it by a step, Page Up and Page
/// Down by a larger one, and Home and End go to the ends. A press on the track
/// moves the nearer knob. A screen reader reads [startLabel] and [endLabel].
///
/// ```dart
/// FrostedRangeSlider(values: const RawRangeValues(20, 80), max: 100, onChanged: (v) => setState(() => price = v), startLabel: 'Lowest price', endLabel: 'Highest price')
/// ```
class FrostedRangeSlider extends StatelessWidget {
  /// A slider with the range [values].
  const FrostedRangeSlider({
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.startLabel,
    this.endLabel,
    this.style,
    super.key,
  }) : assert(max > min, 'A range slider spans some range.'),
       assert(
         divisions == null || divisions > 0,
         'A stepped range slider has steps.',
       ),
       assert(minGap >= 0, 'The gap between the thumbs is not negative.');

  /// The range.
  final RawRangeValues values;

  /// Called when a knob moves; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps there are; null moves freely.
  final int? divisions;

  /// The smallest distance between the knobs.
  final double minGap;

  /// Writes a value for a screen reader, as in Flutter's `RangeSlider`.
  final String Function(double value)? semanticFormatterCallback;

  /// Called when a drag begins.
  final ValueChanged<RawRangeValues>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// The name of the lower knob for a screen reader; null uses
  /// `RawWidgetsLocalizations.rangeSliderStartLabel`, "Minimum".
  final String? startLabel;

  /// The name of the upper knob for a screen reader; null uses
  /// `RawWidgetsLocalizations.rangeSliderEndLabel`, "Maximum".
  final String? endLabel;

  /// Its style, over [FrostedComponentThemes.slider]: `backgroundColor` is the
  /// range between the knobs, and `foregroundColor` the knobs.
  ///
  /// Doesn't use `iconColor`, `padding`, `textStyle` and `iconSize`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    const track = FrostedChromeMetrics.sliderTrack;
    const end = Radius.circular(track / 2);
    // FrostedSlider's style: the stretch, the knobs' colour, outline and edge.
    final s = FrostedStyleLayers(style, t.components.slider, {
      if (onChanged == null) WidgetState.disabled,
    }, t);
    // The knobs at a style's size, else the look's 22; the slider stands at
    // least as tall as a knob.
    const look = Size.square(FrostedChromeMetrics.sliderThumb);
    final knob = (s.sizeConstraints?.constrain(look) ?? look).shortestSide;
    final height = math.max(FrostedChromeMetrics.sliderHeight, knob);
    final thumb = s.shape;
    final cut = thumb is CircleBorder
        ? null
        : s.cut(FrostedCorners.full, alwaysRound: true);
    final knobRadius = FrostedStyleLayers.radiusOf(cut, knob, knob / 2);
    final (thumbEdge, thumbEdges) = s.edgeOf(
      t.glass.rim,
      FrostedStrokes.regular,
    );
    return SizedBox(
      height: height,
      // The click cursor over the track, as a press there moves the nearer
      // thumb (FrostedSlider's); the thumbs keep ui_core's resize cursor.
      child: MouseRegion(
        cursor: onChanged != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        child: RawRangeSlider(
          values: values,
          onChanged: onChanged,
          min: min,
          max: max,
          divisions: divisions,
          minGap: minGap,
          semanticFormatterCallback: semanticFormatterCallback,
          onChangeStart: onChangeStart,
          onChangeEnd: onChangeEnd,
          startLabel: startLabel,
          endLabel: endLabel,
          thumbSize: Size.square(height),
          trackBuilder: (context, range) {
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final bar = Center(
              child: SizedBox(
                height: track,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final w = box.maxWidth;
                    final from = (rtl ? 1 - range.end : range.start) * w;
                    final to = (rtl ? 1 - range.start : range.end) * w;
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: FrostedGlass(
                            material: FrostedMaterial.paint,
                            radius: const BorderRadius.all(end),
                            color: t.glass.track,
                            ring: t.glass.trackEdge,
                          ),
                        ),
                        Positioned(
                          left: from,
                          width: (to - from).clamp(0, w),
                          top: 0,
                          bottom: 0,
                          child: FrostedGlass(
                            material: FrostedMaterial.paint,
                            radius: const BorderRadius.all(end),
                            color: s.fill ?? t.colorScheme.accentText,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
            return FrostedDim(off: !range.enabled, child: bar);
          },
          thumbBuilder: (context, index, states) {
            final face = SizedBox.square(
              dimension: knob,
              child: FrostedGlass(
                material: FrostedMaterial.paint,
                radius: BorderRadius.circular(knobRadius),
                shape: cut,
                // A token theme's dark knob in dark mode (made for a switch's
                // light ink) takes the ink on the track.
                color:
                    s.foreground ??
                    (t.colorScheme.toggleKnob.computeLuminance() > .5
                        ? t.colorScheme.toggleKnob
                        : t.colorScheme.textPrimary),
                // Bounded by its shadow and a white reflection on its rim,
                // never a dark traced edge, as FrostedSlider's knob.
                edge: thumbEdge,
                edges: thumbEdges,
                shadows: s.lift(t.shadows.toggleKnob),
              ),
            );
            return Center(
              child: frostedKnobFor(context, states, face, radius: knobRadius),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<RawRangeValues>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DoubleProperty('minGap', minGap, defaultValue: 0))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'semanticFormatterCallback',
          semanticFormatterCallback,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(StringProperty('startLabel', startLabel, defaultValue: null))
      ..add(StringProperty('endLabel', endLabel, defaultValue: null));
  }
}
