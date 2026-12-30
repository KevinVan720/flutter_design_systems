/// A slider with two thumbs, for a range.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/field.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';

// The two ends of a range are ui_core's, exported with the slider so a
// screen names them without a Material import.
export 'package:ui_core/ui_core.dart' show RawRangeValues;

const double _thumb = 16;
const double _track = 4;

/// A slider with two thumbs for a range, such as a price or a time window. The
/// thumbs can't cross.
///
/// ```dart
/// MinimalRangeSlider(label: const Text('Price'), values: const RawRangeValues(20, 80), min: 0, max: 200, format: (v) => '\$${v.round()}', onChanged: setPrice)
/// ```
class MinimalRangeSlider extends StatelessWidget {
  /// A slider from [min] to [max], at [values].
  const MinimalRangeSlider({
    super.key,
    required this.label,
    required this.values,
    this.min = 0,
    this.max = 1,
    this.onChanged,
    this.onChangeEnd,
    this.divisions,
    this.minGap = 0,
    this.format,
    this.unit,
    this.showLabel = true,
    this.style,
  }) : assert(min < max, 'min is below max'),
       assert(divisions == null || divisions > 0, 'divisions is at least 1'),
       assert(minGap >= 0, 'minGap is never negative');

  /// The label above it, also the name for a screen reader.
  final Widget label;

  /// The start and the end of the range.
  final RawRangeValues values;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Called with the new range; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// Called with the range when a drag ends.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// The number of steps between [min] and [max]; null for any value.
  final int? divisions;

  /// The smallest distance between the two ends.
  final double minGap;

  /// The text of a value, such as `$20`. When null, a number with as many
  /// decimals as the range needs.
  final String Function(double value)? format;

  /// The unit after the values, such as `km`.
  final String? unit;

  /// Whether the label and the values are shown above it.
  final bool showLabel;

  /// Its style, over [MinimalComponentThemes.slider], as [MinimalSlider.style].
  ///
  /// Doesn't use `padding`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final MinimalStyle? style;

  String _figure(BuildContext context, double v) {
    final own = format;
    if (own != null) return own(v);
    final span = (max - min).abs();
    final digits = span >= 10
        ? 0
        : span >= 1
        ? 1
        : 2;
    return RawWidgetsLocalizations.of(context)
        .formatDecimal(v, fractionDigits: digits);
  }

  @override
  Widget build(BuildContext context) {
    assert(
      values.start >= min && values.end <= max,
      'values lie within min..max',
    );
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final enabled = onChanged != null;
    final layers = <MinimalStyle?>[style, t.components.slider];
    final so = RawStyleOf(layers, minimalStates(enabled: enabled));
    final fill = so.backgroundColor ?? t.primary;
    // The thumbs: 16 px, or as a style's `minimumSize`, `fixedSize` and
    // `maximumSize` hold them; the 4 px track keeps its thickness.
    final knob = so.boxSize(const Size.square(_thumb)).shortestSide;
    final floor = RawTapTargets.of(context).sizeOn();
    final unitWords = unit;
    final named = switch (minimalSlotText(label)) {
      final words? => '$words, ',
      null => '',
    };

    final slider = RawRangeSlider(
      values: values,
      min: min,
      max: max,
      divisions: divisions,
      minGap: minGap,
      // Each thumb stands in the tap floor in force, or round its halo.
      thumbSize: Size(
        math.max(floor.width, knob + 8),
        math.max(floor.height, knob + 8),
      ),
      startLabel: '$named${words.minimum}',
      endLabel: '$named${words.maximum}',
      semanticFormatterCallback: (v) => unitWords == null
          ? _figure(context, v)
          : '${_figure(context, v)} $unitWords',
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      trackBuilder: (context, track) => CustomPaint(
        size: const Size(double.infinity, _track),
        painter: _RangeTrackPainter(
          start: track.start,
          end: track.end,
          rtl: Directionality.of(context) == TextDirection.rtl,
          divisions: divisions,
          rail: so.sideColor ?? t.border,
          fill: fill,
          tick: t.textTertiary,
          slot: minimalTrackOutline(t, so),
          // The thumbs' travel stops half a thumb from the part's edges
          // (_bleed); the rail runs on to the edges, as a slider's does.
          overhang: knob / 2,
        ),
      ),
      thumbBuilder: (context, index, states) {
        final ts = RawStyleOf(layers, states);
        final ring = t.focusWidth;
        // The thumb's rim: a style's `side`, else 1.5 px of the fill.
        final rim = ts.side ?? BorderSide(color: fill, width: 1.5);
        return SizedBox.square(
          dimension: knob + 4 + 2 * ring,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (states.down)
                Container(
                  width: knob + 8,
                  height: knob + 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        ts.resolvedOverlayColor ?? fill.withValues(alpha: 0.16),
                  ),
                )
              // Under the pointer, the ring at half strength round the
              // thumb, as shadcn/ui's wears it (hover:ring-4 ring-ring/50).
              else if (states.contains(WidgetState.hovered) && !states.off)
                Container(
                  width: knob + 8,
                  height: knob + 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.ring.withValues(alpha: t.ring.a * 0.5),
                  ),
                ),
              if (states.ring)
                Container(
                  width: knob + 4 + 2 * ring,
                  height: knob + 4 + 2 * ring,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: t.ring, width: ring),
                  ),
                ),
              Container(
                width: knob,
                height: knob,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ts.foregroundColor ?? t.card,
                  border: rim.width <= 0 ? null : Border.fromBorderSide(rim),
                ),
              ),
            ],
          ),
        );
      },
    );

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showLabel)
          ExcludeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: minimalText(
                    label,
                    style: so.textStyle == null
                        ? t.body
                        : t.body.merge(so.textStyle),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox.square(dimension: MinimalSpacing.s8),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        // An en dash, unspaced, as every range in the
                        // look prints (12:00–18:00).
                        text:
                            '${_figure(context, values.start)}–'
                            '${_figure(context, values.end)}',
                        style: t.monoValue.c(t.mutedForeground),
                      ),
                      if (unitWords != null)
                        TextSpan(
                          text: ' $unitWords',
                          style: t.body.c(t.mutedForeground),
                        ),
                    ],
                  ),
                  maxLines: 1,
                ),
              ],
            ),
          ),
        _bleed(slider, knob),
      ],
    );
    // Disabled, the slider says so round its value's words too.
    return enabled
        ? body
        : Semantics(
            enabled: false,
            child: Opacity(opacity: t.disabledOpacity, child: body),
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<RawRangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DoubleProperty('minGap', minGap, defaultValue: 0))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(
        FlagProperty(
          'showLabel',
          value: showLabel,
          ifFalse: 'showLabel: false',
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// [slider], a little wider than the column, so that its thumbs reach both ends
/// of the track.
Widget _bleed(RawRangeSlider slider, double knob) {
  final target = slider.thumbSize;
  final reach = target.width / 2 - knob / 2;
  return SizedBox(
    height: target.height,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -reach,
          right: -reach,
          top: 0,
          bottom: 0,
          child: slider,
        ),
      ],
    ),
  );
}

/// Paints the track, the range and the steps. The track reaches [overhang] past
/// both ends.
class _RangeTrackPainter extends CustomPainter {
  const _RangeTrackPainter({
    required this.start,
    required this.end,
    required this.rtl,
    required this.divisions,
    required this.rail,
    required this.fill,
    required this.tick,
    required this.slot,
    required this.overhang,
  });

  final double start;
  final double end;
  final bool rtl;
  final int? divisions;
  final Color rail;
  final Color fill;
  final Color tick;
  final OutlinedBorder slot;
  final double overhang;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    double x(double f) => (rtl ? 1 - f : f) * size.width;
    void bar(double a, double b, Color colour) {
      final rect = Rect.fromLTRB(
        a < b ? a : b,
        cy - _track / 2,
        a < b ? b : a,
        cy + _track / 2,
      );
      canvas.drawPath(
        // A style's own corners turn with the reading direction.
        slot.getOuterPath(
          rect,
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        ),
        Paint()..color = colour,
      );
    }

    bar(-overhang, size.width + overhang, rail);
    bar(x(start), x(end), fill);
    final steps = divisions;
    if (steps != null && steps > 0 && steps <= 20) {
      for (var i = 0; i <= steps; i++) {
        final f = i / steps;
        // The fill says the range: ticks mark the rail outside it alone,
        // never speckling the accent.
        if (f >= start && f <= end) continue;
        canvas.drawCircle(Offset(x(f), cy), 1, Paint()..color = tick);
      }
    }
  }

  @override
  bool shouldRepaint(_RangeTrackPainter old) =>
      old.start != start ||
      old.end != end ||
      old.rtl != rtl ||
      old.divisions != divisions ||
      old.rail != rail ||
      old.fill != fill ||
      old.slot != slot ||
      old.overhang != overhang;
}
