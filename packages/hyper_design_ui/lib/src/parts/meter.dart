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
/// HyperMeter(
///   value: 46,
///   max: 64,
///   high: 56,
///   semanticLabel: 'Storage',
///   semanticValue: '46 of 64 GB',
/// )
/// ```
///
/// {@category Feedback}
class HyperMeter extends StatelessWidget {
  /// A meter at [value] between [min] and [max].
  const HyperMeter({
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
  /// HyperMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const HyperMeter.parts(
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

  /// The parts, in order ([HyperMeter.parts]); null: it measures one thing.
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

  /// Its look over [HyperThemeData.meterStyle]: the accent, the value's bar
  /// ([HyperStyle.backgroundColor]) and the least size, whose height is the
  /// bar's.
  final HyperStyle? style;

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
      final layers = [style, HyperTheme.of(context).meterStyle];
      final own = HyperPart(context, layers, const {});
      final part = d.zone == RawMeterZone.optimum
          ? own
          : HyperPart(context, [
              HyperStyle(
                backgroundColor: WidgetStatePropertyAll(
                  hyperZoneInk(own, d.zone),
                ),
              ),
              ...layers,
            ], const {});
      final height = own.look.minimumSize?.height ?? 6;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: own.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: HyperSprung(
          value: d.fraction,
          motion: HyperMotion.fold,
          builder: (context, fraction, _) => HyperValueTrack(
            part: part,
            fraction: fraction,
            thickness: height,
          ),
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// The colours of the parts, in order.
const _colours = [
  Color(0xFFFFC21F),
  Color(0xFFFF8A1F),
  Color(0xFFFA4B44),
  Color(0xFFC63FE4),
  Color(0xFF2F86F0),
  Color(0xFF2CCB84),
  Color(0xFF14BFC4),
  Color(0xFF8187A2),
];

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final HyperMeter meter;

  static const double _height = 18;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      meter.style,
      HyperTheme.of(context).meterStyle,
    ], const {});
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: HyperMotion.fold,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the bar itself.
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: SizedBox(
                height: part.look.minimumSize?.height ?? _height,
                child: _bar(part, details),
              ),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: 8),
            _legend(context, part, details),
          ],
        ],
      ),
    );
  }

  Color _colour(RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? _colours[i % _colours.length];

  // The parts lie against each other, and the bar's ends are round.
  Widget _bar(HyperPart part, RawPartsMeterDetails details) {
    final active = details.active;
    return ClipRRect(
      borderRadius: BorderRadius.circular(part.feel.corners == 0 ? 0 : 100),
      child: ColoredBox(
        color: part.ground.trackColor(part.colors),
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
                math.max(from + 3, (piece.start + piece.share) * width),
              );
              cells.add(
                PositionedDirectional(
                  key: ValueKey(i),
                  start: from,
                  width: math.max(0, end - from),
                  top: 0,
                  bottom: 0,
                  child: HyperSprung(
                    value: active == null || active == i ? 1 : 0.28,
                    motion: HyperMotion.colour,
                    effects: true,
                    builder: (context, share, _) => ColoredBox(
                      color: _colour(
                        details,
                        i,
                      ).withValues(alpha: share.clamp(0, 1)),
                    ),
                  ),
                ),
              );
              from = end;
            }
            return Stack(children: cells);
          },
        ),
      ),
    );
  }

  Widget _legend(
    BuildContext context,
    HyperPart part,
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
        child: HyperSurface(
          feel: part.feel,
          face: HyperFace(
            fill: c.wash.withValues(alpha: picked ? 0.06 : 0),
            radius: 12 * part.feel.corners!,
            smooth: HyperFace.soft,
            line: focused ? 1 : 0,
            lineGap: -2,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(18),
                  child: Center(
                    child: SizedBox.square(
                      dimension: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < details.parts.length
                              ? _colour(details, i)
                              : c.off,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        all[i].label,
                        style: part.text(type.secondary, part.ink(c.inkMuted)),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        all[i].valueText,
                        style: type.bodyStrong.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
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
        const past = 10.0;
        final wide = box.maxWidth + 2 * past;
        final least = MediaQuery.textScalerOf(context).scale(132);
        final across = _columns(all.length, wide ~/ math.max(1, least));
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            runSpacing: 2,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: wide / across, child: item(i)),
            ],
          ),
        );
      },
    );
  }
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
