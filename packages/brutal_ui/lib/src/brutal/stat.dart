/// [BrutalStat], a number with its label.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'block.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawStatGroup, RawStatTrend, RawStatValuePart;

/// A number with its [label], such as the income of a month, with its [change],
/// a [comparison], a small chart of its [history] and a [footnote].
///
/// A change for the better has the accent colour, one for the worse the danger
/// colour. A screen reader reads all of it as one sentence. With [onPressed] it
/// is a button.
///
/// Put several beside each other into a [RawStatGroup], so that their numbers
/// have the same size, and into a [Row] with `CrossAxisAlignment.baseline`, so
/// that they stand on one line.
///
/// ```dart
/// BrutalStat(label: 'Revenue', value: r'$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class BrutalStat extends StatelessWidget {
  /// A number [value] with a [label].
  const BrutalStat({
    super.key,
    required this.label,
    required this.value,
    this.valueParts,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.history,
    this.historySummary,
    this.footnote,
    this.icon,
    this.onPressed,
    this.style,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// The label, such as "Revenue".
  final String label;

  /// The number as text, such as "\$12,400".
  final String value;

  /// The [value] in parts, such as "15", "h", "45", "m", with smaller units;
  /// null shows it as one text.
  final List<RawStatValuePart>? valueParts;

  /// How much the number has changed, without a sign, such as "12%"; null shows
  /// no change.
  final String? change;

  /// Whether the number went up or down. It is needed with a [change].
  final RawStatTrend? trend;

  /// Whether more is better; false for a number such as refunds.
  final bool increaseIsPositive;

  /// What the number is compared with, such as "vs last month".
  final String? comparison;

  /// Earlier values for the small chart, the last one being the current; null
  /// shows no chart.
  final List<double>? history;

  /// A sentence about the chart for a screen reader, such as "rising for 6
  /// weeks".
  final String? historySummary;

  /// A text below all of it, such as "Updated 5 min ago".
  final String? footnote;

  /// An icon before the label.
  final Widget? icon;

  /// Called on a tap; null when it isn't a button.
  final VoidCallback? onPressed;

  /// The style of its card, over [BrutalThemeData.blockStyle], as that of a
  /// [BrutalBlock].
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final stat = RawStat(
      label: label,
      value: value,
      valueParts: valueParts,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      history: history,
      historySummary: historySummary,
      footnote: footnote,
      builder: (context, d) {
        final quiet = type.caption.copyWith(color: c.textMuted);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: BrutalSpacing.small,
          children: [
            Row(
              spacing: BrutalSpacing.small,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(size: 16, color: c.foreground),
                    child: icon,
                  ),
                Expanded(
                  child: Text(
                    theme.letters(
                      d.label,
                      locale: Localizations.maybeLocaleOf(context),
                    ),
                    semanticsLabel: d.label,
                    style: type.caption.copyWith(color: c.foreground),
                  ),
                ),
              ],
            ),
            RawStatValue(
              fit: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    for (final part in d.valueParts)
                      TextSpan(
                        text: part.text,
                        style: part.isUnit
                            ? type.title.copyWith(color: c.textMuted)
                            : null,
                      ),
                  ],
                ),
                maxLines: 1,
                softWrap: false,
                style: type.headline.copyWith(
                  color: c.foreground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (d.signedChange != null || d.comparison != null)
              Wrap(
                spacing: BrutalSpacing.small,
                runSpacing: BrutalSpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    _ChangeTag(
                      words: moved,
                      trend: d.trend!,
                      sentiment: d.sentiment,
                    ),
                  if (d.comparison case final words?) Text(words, style: quiet),
                ],
              ),
            if (d.history.isNotEmpty)
              SizedBox(
                height: 28,
                width: double.infinity,
                child: CustomPaint(
                  painter: _HistoryPainter(
                    values: d.history,
                    direction: Directionality.of(context),
                    ink: c.foreground,
                    now: c.signal,
                    edge: theme.ruleColor,
                  ),
                ),
              ),
            if (d.footnote case final note?) Text(note, style: quiet),
          ],
        );
      },
    );
    final block = BrutalBlock(onTap: onPressed, style: style, child: stat);
    // A button round the stat says the stat's sentence as its own.
    return onPressed == null ? block : MergeSemantics(child: block);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(EnumProperty<RawStatTrend>('trend', trend, defaultValue: null))
      ..add(
        FlagProperty(
          'increaseIsPositive',
          value: increaseIsPositive,
          ifFalse: 'a fall is good news',
          defaultValue: true,
        ),
      )
      ..add(StringProperty('comparison', comparison, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(
        FlagProperty(
          'pressable',
          value: onPressed != null,
          ifTrue: 'pressable',
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// The change on a square tag: the arrow and the signed figure, in signal for
// good news, danger for bad, plain when it held.
class _ChangeTag extends StatelessWidget {
  const _ChangeTag({
    required this.words,
    required this.trend,
    required this.sentiment,
  });

  final String words;
  final RawStatTrend trend;
  final RawStatSentiment sentiment;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final (fill, ink) = switch (sentiment) {
      RawStatSentiment.positive => (c.signal, c.onSignal),
      RawStatSentiment.negative => (c.danger, c.onDanger),
      RawStatSentiment.neutral => (c.surface, c.foreground),
    };
    return BrutalSurface(
      decoration: BrutalSurfaceDecoration(
        fill: fill,
        border: theme.ruleColor,
        foreground: ink,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BrutalSpacing.small,
          vertical: BrutalSpacing.tight,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: BrutalSpacing.tight,
          children: [
            Icon(
              switch (trend) {
                RawStatTrend.up => LucideIcons.arrowUp,
                RawStatTrend.down => LucideIcons.arrowDown,
                RawStatTrend.flat => LucideIcons.minus,
              },
              size: MediaQuery.textScalerOf(context).scale(14),
              color: ink,
            ),
            Flexible(
              child: Text(
                words,
                style: theme.textTheme.caption.copyWith(
                  color: ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// The micro chart: a square block per value in the text colour, now in
// signal edged in the rule; a zero is a 2 px stub. Oldest at the reading
// start.
class _HistoryPainter extends CustomPainter {
  const _HistoryPainter({
    required this.values,
    required this.direction,
    required this.ink,
    required this.now,
    required this.edge,
  });

  final List<double> values;
  final TextDirection direction;
  final Color ink;
  final Color now;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final peak = values.fold<double>(0, math.max);
    final n = values.length;
    final band = size.width / n;
    final bar = math.max(2.0, band * .6);
    for (var i = 0; i < n; i++) {
      final v = values[i];
      final h = peak <= 0 || v <= 0
          ? 2.0
          : math.max(2.0, size.height * v / peak);
      final slot = direction == TextDirection.rtl ? n - 1 - i : i;
      final rect = Rect.fromLTWH(
        slot * band + (band - bar) / 2,
        size.height - h,
        bar,
        h,
      );
      final last = i == n - 1;
      canvas.drawRect(rect, Paint()..color = last ? now : ink);
      if (last) {
        canvas.drawRect(
          rect.deflate(.75),
          Paint()
            ..color = edge
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_HistoryPainter old) =>
      !listEquals(old.values, values) ||
      old.direction != direction ||
      old.ink != ink ||
      old.now != now ||
      old.edge != edge;
}
