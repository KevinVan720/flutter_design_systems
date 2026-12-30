import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// What fills a whole, part by part, like what is on a disk: each in a colour of
/// its own, side by side, and under them a line for each with its name and its
/// value. A pointer, a tap or the arrow keys pick one, and the others are faint.
///
/// How far one thing is goes in an `AntProgress`.
///
/// ```dart
/// AntMeter(
///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
///   semanticLabel: 'Storage',
///   total: 256,
///   freeLabel: 'Free',
///   formatValue: (value) => '${value.round()} GB',
/// )
/// ```
///
/// {@category Feedback}
class AntMeter extends StatelessWidget {
  /// A bar of [parts], with their names under it.
  const AntMeter(
    this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.labelText,
    this.thickness,
    this.semanticLabel,
    this.style,
  });

  /// The parts, in order.
  final List<RawMeterPart> parts;

  /// The whole the [parts] are of; null, or less than they are together: their
  /// sum.
  final double? total;

  /// What is left of [total], in words ("Free"), which makes it a part to pick
  /// as the others; null: only the empty track.
  final String? freeLabel;

  /// A part's value in words ("84.2 GB"); null: the reader's number alone.
  final String Function(double value)? formatValue;

  /// Whether each part has a line under the bar with its name and its value.
  final bool legend;

  /// Hears the part picked, by its place in [parts], or [parts]' length for what
  /// is free; null: none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The label above it.
  final String? labelText;

  /// How thick the bar is; 8 when null, as an `AntProgress` is.
  final double? thickness;

  /// What a screen reader calls it, where no [labelText] shows a name.
  final String? semanticLabel;

  /// Its look over [AntThemeData.meterStyle]: the track under the bar
  /// ([AntStyle.backgroundColor]) and the words.
  final AntStyle? style;

  // Between two parts of the bar.
  static const double _gap = 2;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).meterStyle,
    ], const {});
    final c = part.colors;
    final name = labelText;
    final thick = thickness ?? 8;
    return RawPartsMeter(
      parts: parts,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: name ?? semanticLabel ?? '',
      motion: const RawMotion.timed(duration: antMid, curve: antEaseInOut),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (name != null) ...[
            ExcludeSemantics(
              child: Text(
                name,
                style: part.text(part.type.base, part.ink(c.text)),
              ),
            ),
            const SizedBox(height: 4),
          ],
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the bar itself.
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: SizedBox(height: thick, child: _bar(part, details, thick)),
            ),
          ),
          if (legend) ...[const SizedBox(height: 2), _legend(part, details)],
        ],
      ),
    );
  }

  Color _rail(AntPart part) =>
      part.look.backgroundColor ??
      (part.isMobile ? part.colors.border : part.colors.fillSecondary);

  Color _colour(AntPart part, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ??
      antSeriesColor(AntPart(part.context, const [], const {}), i);

  Widget _bar(
    AntPart part,
    RawPartsMeterDetails details,
    double thick,
  ) => ClipRRect(
    borderRadius: BorderRadius.circular(thick),
    child: ColoredBox(
      color: _rail(part),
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
              math.max(from + 4 + _gap, (piece.start + piece.share) * width),
            );
            final last = end >= width - 1;
            final faint = details.active != null && details.active != i;
            cells.add(
              PositionedDirectional(
                key: ValueKey(i),
                start: from,
                width: math.max(0, end - from),
                top: 0,
                bottom: 0,
                child: ColoredBox(
                  // The page shows between two parts.
                  color: part.colors.container,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: last ? 0 : _gap),
                    child: AnimatedOpacity(
                      opacity: faint ? antFaded : 1,
                      duration: rawReduceMotionOf(context)
                          ? Duration.zero
                          : antMid,
                      child: ColoredBox(color: _colour(part, details, i)),
                    ),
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

  Widget _legend(AntPart part, RawPartsMeterDetails details) {
    final c = part.colors;
    final scaler = MediaQuery.textScalerOf(part.context);
    final words = part.text(part.type.base, part.ink(c.text));
    final all = [...details.parts, ?details.free];
    Widget row(int i) {
      final picked = details.active == i;
      return RawPartsMeterItem(
        index: i,
        child: AntSurface(
          face: AntFace(
            fill: c.fillTertiary.withValues(
              alpha: picked ? c.fillTertiary.a : 0,
            ),
            radius: part.corners.sm,
            focus: picked && details.states.contains(WidgetState.focused),
            focusGap: -2,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                part.metrics.controlHeight,
                RawTapTargets.of(part.context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  // What is free is the empty track, as on the bar.
                  AntChartMark(
                    i < details.parts.length
                        ? _colour(part, details, i)
                        : _rail(part),
                    isDot: true,
                  ),
                  const SizedBox(width: 8),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text(all[i].label, style: words),
                        Text(
                          all[i].valueText,
                          style: words.copyWith(
                            color: c.textTertiary,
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
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        // The rows reach past the bar at both sides, so that their marks and
        // values stand in line with it.
        const gap = 8.0, past = 8.0;
        final wide = box.maxWidth + 2 * past;
        final across = _columns(
          all.length,
          math.min(3, (wide + gap) ~/ (scaler.scale(200) + gap)),
        );
        final width = (wide - gap * (across - 1)) / across;
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: gap,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: width, child: row(i)),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawMeterPart>('parts', parts))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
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
