import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart' show WeSwatch, weSeriesColor;
import 'common.dart';
import 'gauge.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// How full something is on a known scale: storage, a battery, a password's
/// strength. For work that goes on, use a progress bar.
///
/// With [low], [high] and [optimum] given, a reading that needs a look has the
/// colour of a warning and one that is wrong is red.
///
/// ```dart
/// WeMeter(
///   value: 46,
///   max: 64,
///   high: 56,
///   semanticLabel: 'Storage',
///   semanticValue: '46 of 64 GB',
/// )
/// ```
///
/// {@category Feedback}
class WeMeter extends StatelessWidget {
  /// A meter at [value] between [min] and [max].
  const WeMeter({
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
  /// colour of its own, side by side, and under them each one's name and value. A
  /// pointer, a tap or the arrow keys pick one, and the others grow faint.
  ///
  /// ```dart
  /// WeMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const WeMeter.parts(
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

  /// The parts, in order ([WeMeter.parts]); null: it measures one thing.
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

  /// Its look over [WeThemeData.meterStyle]: the value's bar
  /// ([WeStyle.backgroundColor]) and the least size, whose height is the
  /// bar's.
  final WeStyle? style;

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
      final layers = [style, WeTheme.of(context).meterStyle];
      final own = WePart(context, layers, const {});
      final part = d.zone == RawMeterZone.optimum
          ? own
          : WePart(context, [
              WeStyle(
                backgroundColor: WidgetStatePropertyAll(weZoneInk(own, d.zone)),
              ),
              ...layers,
            ], const {});
      final height = own.look.minimumSize?.height ?? 8;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: own.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: d.fraction),
          duration: rawReduceMotionOf(context) ? Duration.zero : weSlow,
          curve: weEase,
          builder: (context, fraction, _) {
            final face = part.face(
              WeFace(fill: part.colors.accent, radius: _corner),
              rim: false,
            );
            return WeSurface(
              face: face.copyWith(fill: part.colors.line),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: fraction,
                  heightFactor: 1,
                  child: WeSurface(face: face),
                ),
              ),
            );
          },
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

const double _corner = 2;

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final WeMeter meter;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      meter.style,
      WeTheme.of(context).meterStyle,
    ], const {});
    final height = part.look.minimumSize?.height ?? 8;
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: const RawMotion.timed(
        duration: weSlow,
        curve: weEase,
        exact: true,
      ),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: SizedBox(
              height: height,
              child: _bar(context, part, details),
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

  Color _shade(WePart part, RawPartsMeterDetails details, int i) {
    final color =
        details.parts[i].color ??
        weSeriesColor(part.colors, i, details.parts.length);
    final active = details.active;
    return active == null || active == i
        ? color
        : color.withValues(alpha: color.a * weOffShare);
  }

  Widget _bar(
    BuildContext context,
    WePart part,
    RawPartsMeterDetails details,
  ) => LayoutBuilder(
    builder: (context, box) {
      const gap = 1.0;
      final width = box.maxWidth;
      final outer =
          part.look.borderRadius?.resolve(part.direction).topLeft ??
          const Radius.circular(_corner);
      final pieces = <Widget>[];
      var from = 0.0;
      for (final (i, piece) in details.parts.indexed) {
        if (piece.share <= 0) continue;
        // The least still shows its colour.
        final end = math.min(
          width,
          math.max(from + 3, (piece.start + piece.share) * width),
        );
        final last = end >= width - gap - 0.5;
        pieces.add(
          PositionedDirectional(
            key: ValueKey(i),
            start: from,
            width: math.max(0, (last ? width : end - gap) - from),
            top: 0,
            bottom: 0,
            child: ColoredBox(color: _shade(part, details, i)),
          ),
        );
        from = end;
      }
      return ClipRRect(
        borderRadius: BorderRadius.all(outer),
        child: Stack(
          children: [
            ...pieces,
            if (width - from > gap)
              PositionedDirectional(
                start: from,
                end: 0,
                top: 0,
                bottom: 0,
                child: ColoredBox(
                  color: details.active == details.parts.length
                      ? part.colors.inkFaint
                      : part.colors.line,
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _legend(
    BuildContext context,
    WePart part,
    RawPartsMeterDetails details,
  ) {
    final c = part.colors;
    final all = [...details.parts, ?details.free];
    Widget item(int i) {
      final picked = details.active == i;
      return RawPartsMeterItem(
        index: i,
        child: WeSurface(
          face: WeFace(
            radius: part.corners.tag,
            focus: picked && details.states.contains(WidgetState.focused),
            // Clear of the dot before the name and of the last figure.
            focusGap: 4,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                WeSwatch(
                  i < details.parts.length ? _shade(part, details, i) : c.line,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    all[i].label,
                    style: part.text(part.type.secondary, part.ink(c.inkMuted)),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  all[i].valueText,
                  style: part.type.secondary.copyWith(
                    color: c.ink,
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
        const between = 32.0;
        final least = MediaQuery.textScalerOf(context).scale(180);
        final across = _columns(
          all.length,
          math.min(3, (box.maxWidth + between) ~/ (least + between)),
        );
        final width = (box.maxWidth - between * (across - 1)) / across;
        return Wrap(
          spacing: between,
          children: [
            for (var i = 0; i < all.length; i++)
              SizedBox(width: width, child: item(i)),
          ],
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
