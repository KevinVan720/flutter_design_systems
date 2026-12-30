import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart' show oneSeriesColor;
import 'common.dart';
import 'gauge.dart';
import 'slider.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// How full something is on a known scale: storage, a battery, a password's
/// strength. For work that goes on, use a progress bar.
///
/// With [low], [high] and [optimum] given, a reading that needs a look has the
/// colour of a warning and one that is wrong is red.
///
/// ```dart
/// OneMeter(
///   value: 46,
///   max: 64,
///   high: 56,
///   semanticLabel: 'Storage',
///   semanticValue: '46 of 64 GB',
/// )
/// ```
///
/// {@category Feedback}
class OneMeter extends StatelessWidget {
  /// A meter at [value] between [min] and [max].
  const OneMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : assert(min < max, 'min is not under max'),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = true,
       onActivePartChanged = null;

  /// A meter of several [parts] of one whole, like what fills a disk: each in a
  /// colour of its own, side by side, and under them each one's name and value.
  /// A pointer, a tap or the arrow keys pick one, and the others step back.
  ///
  /// ```dart
  /// OneMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const OneMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null,
       semanticValue = null;

  /// The parts, in order ([OneMeter.parts]); null: it measures one thing.
  final List<RawMeterPart>? parts;

  /// The whole the [parts] are of; null, or less than they are together: their
  /// sum.
  final double? total;

  /// What is left of [total], in words ("Free"), which makes it a part to pick
  /// as the others; null: only the empty track.
  final String? freeLabel;

  /// A part's value in words ("84.2 GB"); null: the reader's number alone.
  final String Function(double value)? formatValue;

  /// Whether each part has its name and its value under the bar.
  final bool legend;

  /// Hears the part picked, by its place in [parts], or [parts]' length for what
  /// is free; null: none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The reading.
  final double value;

  /// The least it can be.
  final double min;

  /// The most it can be.
  final double max;

  /// Under this the reading is low.
  final double? low;

  /// Over this the reading is high.
  final double? high;

  /// The best reading: it says which end of the scale is the good one.
  final double? optimum;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The reading for a screen reader; null, its share of the scale.
  final String? semanticValue;

  /// Its look over [OneThemeData.meterStyle]: the accent, the value's bar
  /// ([OneStyle.backgroundColor]) and the least size, whose height is the
  /// bar's.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _one(context) : _PartsMeter(this);

  Widget _one(BuildContext context) => RawMeter(
    value: value,
    min: min,
    max: max,
    low: low,
    high: high,
    optimum: optimum,
    semanticLabel: semanticLabel,
    semanticValue: semanticValue,
    builder: (context, d) {
      final layers = [style, OneTheme.of(context).meterStyle];
      final own = OnePart(context, layers, const {});
      final part = d.zone == RawMeterZone.optimum
          ? own
          : OnePart(context, [
              OneStyle(
                backgroundColor: WidgetStatePropertyAll(
                  oneZoneInk(own, d.zone),
                ),
              ),
              ...layers,
            ], const {});
      final height = own.look.minimumSize?.height ?? 9.6;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: own.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: OneSprung(
          value: d.fraction,
          motion: OneMotion.fold,
          builder: (context, fraction, _) =>
              OneValueTrack(part: part, fraction: fraction, thickness: height),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final OneMeter meter;

  static const double _height = 14, _gap = 2;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      meter.style,
      OneTheme.of(context).meterStyle,
    ], const {});
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: OneMotion.fold,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the bar itself.
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: SizedBox(
                height: part.look.minimumSize?.height ?? _height,
                child: _bar(part, details),
              ),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: 6),
            _legend(context, part, details),
          ],
        ],
      ),
    );
  }

  Color _colour(OnePart part, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? oneSeriesColor(part, i);

  // The bar's ends are round, and a line of the ground stands between two parts.
  Widget _bar(OnePart part, RawPartsMeterDetails details) {
    final active = details.active;
    return ClipRRect(
      borderRadius: BorderRadius.circular(part.feel.corners == 0 ? 0 : 100),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          final cells = <Widget>[];
          var from = 0.0;
          for (final (i, piece) in details.parts.indexed) {
            if (piece.share <= 0) continue;
            // The least still shows its colour.
            final end = math.min(
              width,
              math.max(from + 4, (piece.start + piece.share) * width),
            );
            cells.add(
              PositionedDirectional(
                key: ValueKey(i),
                start: from,
                width: math.max(0, end - from - (end < width ? _gap : 0)),
                top: 0,
                bottom: 0,
                child: OneSprung(
                  value: active == null || active == i ? 1 : 0.3,
                  motion: OneMotion.colour,
                  effects: true,
                  builder: (context, share, _) => ColoredBox(
                    color: _colour(
                      part,
                      details,
                      i,
                    ).withValues(alpha: share.clamp(0, 1)),
                  ),
                ),
              ),
            );
            from = end;
          }
          return Stack(
            children: [
              ...cells,
              if (from < width)
                PositionedDirectional(
                  start: from,
                  end: 0,
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: part.colors.track),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _legend(
    BuildContext context,
    OnePart part,
    RawPartsMeterDetails details,
  ) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final all = [...details.parts, ?details.free];
    Widget item(int i) {
      final picked = details.active == i;
      final focused = picked && details.states.contains(WidgetState.focused);
      return RawPartsMeterItem(
        index: i,
        child: OneSurface(
          feel: part.feel,
          face: OneFace(
            fill: c.wash.withValues(alpha: picked ? 0.06 : 0),
            radius: 12 * part.feel.corners!,
            line: focused ? 1 : 0,
            lineGap: -2,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _past, vertical: 8),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < details.parts.length
                          ? _colour(part, details, i)
                          : c.track,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    all[i].label,
                    style: part.text(
                      type.reading.copyWith(height: 1.35),
                      part.ink(c.ink),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  all[i].valueText,
                  style: type.reading.copyWith(
                    height: 1.35,
                    color: c.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        // They reach past the bar at both sides, so that the first dot stands
        // where the bar begins.
        const between = 24.0;
        final least = MediaQuery.textScalerOf(context).scale(180);
        final across = _columns(
          all.length,
          math.min(3, (box.maxWidth + between) ~/ (least + between)),
        );
        final width = (box.maxWidth - between * (across - 1)) / across;
        return OverflowBox(
          maxWidth: box.maxWidth + 2 * _past,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: between - 2 * _past,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: width + 2 * _past, child: item(i)),
            ],
          ),
        );
      },
    );
  }

  static const double _past = 8;
}

// As many columns as there is room for, but fewer where that leaves less of the
// last row empty: six go in three and three, not in four and two.
int _columns(int count, int room) {
  var best = 1, empty = count;
  for (var n = 2; n <= math.min(count, room); n++) {
    final left = -count % n;
    if (left <= empty) (best, empty) = (n, left);
  }
  return best;
}
