import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';
import 'progress.dart';
import 'tone.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A bar that shows how much of something is used, such as a disk or a budget.
///
/// With [low] or [high] the colour shows whether the value is good. For
/// something that is still running, use a [SpectrumProgressBar].
///
/// ```dart
/// const SpectrumMeter(
///   labelText: 'Storage',
///   value: 0.82,
///   high: 0.8,
///   optimum: 0,
/// )
/// ```
///
/// [SpectrumMeter.parts] shows several parts of a whole.
///
/// {@category Feedback}
class SpectrumMeter extends StatelessWidget {
  /// A meter for [value].
  const SpectrumMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.labelText,
    this.valueText,
    this.tone = SpectrumTone.informative,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.semanticLabel,
    this.style,
  }) : assert(min < max, 'min is not under max'),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = true,
       onActivePartChanged = null;

  /// A meter for several [parts] of a whole, such as what fills a disk. A
  /// pointer, a finger or the arrow keys pick one.
  ///
  /// ```dart
  /// SpectrumMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const SpectrumMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.labelText,
    this.size = SpectrumSize.m,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null,
       valueText = null,
       tone = SpectrumTone.informative,
       staticColor = null;

  /// The parts, in order, in a [SpectrumMeter.parts].
  final List<RawMeterPart>? parts;

  /// The value of the whole. When it is null or less than the sum of the
  /// [parts], the sum is the whole.
  final double? total;

  /// The label for what is left of [total], such as "Free"; null for none.
  final String? freeLabel;

  /// Writes one of the values in [parts], such as with a unit; as a plain
  /// number when null.
  final String Function(double value)? formatValue;

  /// Whether the names and values of [parts] are listed below the bar.
  final bool legend;

  /// Called with the index of the picked part, which is the length of [parts]
  /// for what is left, and with null when none is picked.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value; outside [min] and [max] it is shown at the end.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Below this the value is low; null for no such limit.
  final double? low;

  /// Above this the value is high; null for no such limit.
  final double? high;

  /// The best value. It decides whether low or high is good; the middle when
  /// null.
  final double? optimum;

  /// The label.
  final String? labelText;

  /// The value as text, shown beside the label; a percentage when null.
  final String? valueText;

  /// The kind of a good value, which sets its colour.
  final SpectrumTone tone;

  /// How thick the bar and how large the text is.
  final SpectrumSize size;

  /// White or black, for a meter on a picture or a coloured background.
  final SpectrumStaticColor? staticColor;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.meterStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the filled part,
  /// `backgroundColor`, that of the rest, `textStyle`, and the height of
  /// `minimumSize`. With [parts], `foregroundColor` is that of their names, and
  /// `backgroundColor` isn't used.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _one(context) : _PartsMeter(this);

  Widget _one(BuildContext context) {
    final share = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final words =
        valueText ?? RawWidgetsLocalizations.of(context).formatPercent(share);
    return RawMeter(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      semanticLabel: labelText ?? semanticLabel,
      semanticValue: words,
      builder: (context, details) {
        final part = SpectrumPart(
          context,
          [style, SpectrumTheme.of(context).meterStyle],
          const {},
          size: size,
        );
        final now = switch (details.zone) {
          RawMeterZone.optimum => tone,
          RawMeterZone.suboptimal => SpectrumTone.notice,
          _ => SpectrumTone.negative,
        };
        return SpectrumBar(
          part: part,
          labelText: labelText,
          valueText: words,
          staticColor: staticColor,
          fill:
              part.look.foregroundColor ??
              staticColor?[900] ??
              now.mark(part.colors),
          fraction: details.fraction,
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('valueText', valueText, defaultValue: null))
      ..add(EnumProperty<SpectrumTone>('tone', tone, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final SpectrumMeter meter;

  // Between two parts of the bar.
  static const double _gap = 2;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(
      context,
      [meter.style, SpectrumTheme.of(context).meterStyle],
      const {},
      size: meter.size,
    );
    final name = meter.labelText;
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: name ?? meter.semanticLabel ?? '',
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 150),
        curve: spectrumEase,
      ),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (name != null) ...[
            ExcludeSemantics(
              child: Text(
                name,
                style: part.text(part.words, part.colors.subdued),
              ),
            ),
            const SizedBox(height: 4),
          ],
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the bar itself.
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                height: part.look.minimumSize?.height ?? part.px(12),
                child: _bar(part, details),
              ),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: 4),
            _legend(context, part, details),
          ],
        ],
      ),
    );
  }

  Color _colour(SpectrumPart part, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? spectrumSeriesColor(part, i);

  Widget _bar(SpectrumPart part, RawPartsMeterDetails details) => ClipPath(
    clipper: const ShapeBorderClipper(shape: StadiumBorder()),
    child: ColoredBox(
      color: part.colors.gray[300],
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
                  color: part.colors.base,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: last ? 0 : _gap),
                    child: AnimatedOpacity(
                      opacity: faint ? spectrumFaded : 1,
                      duration: rawReduceMotionOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 150),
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

  Widget _legend(
    BuildContext context,
    SpectrumPart part,
    RawPartsMeterDetails details,
  ) {
    final c = part.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final words = part.text(part.words, part.ink(c.body));
    final all = [...details.parts, ?details.free];
    Widget row(int i) {
      final picked = details.active == i;
      return RawPartsMeterItem(
        index: i,
        child: SpectrumSurface(
          face: SpectrumFace(
            fill: c.gray[100].withValues(alpha: picked ? 1 : 0),
            radius: part.corners.control,
            focus: picked && details.states.contains(WidgetState.focused),
            focusGap: -2,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                part.height,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  // What is free is the empty track, as on the bar.
                  SpectrumSwatch(
                    i < details.parts.length
                        ? _colour(part, details, i)
                        : c.gray[300],
                    size: 12,
                  ),
                  const SizedBox(width: 8),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: RawWrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text(all[i].label, style: words),
                        Text(
                          all[i].valueText,
                          style: words.copyWith(
                            color: c.subdued,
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
        final two = wide >= scaler.scale(part.px(200)) * 2 + gap;
        final across = two ? (wide - gap) / 2 : wide;
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: RawWrap(
            spacing: gap,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: across, child: row(i)),
            ],
          ),
        );
      },
    );
  }
}
