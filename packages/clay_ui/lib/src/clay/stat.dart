/// A card with one number, such as the sales of a month.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show ClaySparkline;
import 'display.dart' show ClayTag, ClayTagTone;
import 'lists.dart' show ClayCard;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawStatGroup, RawStatTrend, RawStatValuePart;

/// A card with one number, such as the sales of a month: a [label], the [value]
/// and, if you give them, its [change] with a [comparison], a small chart of
/// its [history] and a [footnote]. With [onPressed] the card can be pressed.
///
/// A long number becomes smaller to fit. Set [increaseIsPositive] to false if
/// less is better.
///
/// ```dart
/// ClayStat(label: 'Revenue', value: '\$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class ClayStat extends StatelessWidget {
  /// The number [value], called [label].
  const ClayStat({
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
    this.color,
    this.style,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What the number is, such as "Revenue".
  final String label;

  /// The number as a text.
  final String value;

  /// The number in pieces, so that its units can be smaller, such as
  /// `[RawStatValuePart('15'), RawStatValuePart.unit('h')]`; null shows
  /// [value]. A screen reader still reads [value].
  final List<RawStatValuePart>? valueParts;

  /// How much the number changed, as text without a sign, such as "12%". Needs
  /// a [trend].
  final String? change;

  /// Whether the number went up, went down or stayed; needed with a [change].
  final RawStatTrend? trend;

  /// Whether a rise is good, as for sales, or bad, as for costs. It decides the
  /// colour of the [change].
  final bool increaseIsPositive;

  /// What the change is compared with, such as "vs last month".
  final String? comparison;

  /// Earlier values for a small line chart, the oldest first.
  final List<double>? history;

  /// What the small chart shows, for a screen reader, such as "rising for 6
  /// months".
  final String? historySummary;

  /// A note at the bottom of the card, such as "Updated 5 min ago".
  final String? footnote;

  /// An icon before the label.
  final Widget? icon;

  /// Called when the card is pressed; null for one that can't be pressed.
  final VoidCallback? onPressed;

  /// The colour of the card, such as a pastel colour; null uses that of the
  /// theme.
  final Color? color;

  /// The style of its card; see [ClayCard.style].
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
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
        final ink = DefaultTextStyle.of(context).style.color;
        final figure = type.display.copyWith(
          color: ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final quiet = type.secondary;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: ClaySpacing.small,
          children: [
            Row(
              spacing: ClaySpacing.small,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(
                      size: MediaQuery.textScalerOf(context).scale(18),
                      color: quiet.color,
                    ),
                    child: icon,
                  ),
                Expanded(child: Text(d.label, style: type.label)),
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
                            ? type.headline.copyWith(color: ink)
                            : null,
                      ),
                  ],
                ),
                maxLines: 1,
                softWrap: false,
                style: figure,
              ),
            ),
            if (d.signedChange != null || d.comparison != null)
              Wrap(
                spacing: ClaySpacing.small,
                runSpacing: ClaySpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    // A column too narrow for the tag at large text sets
                    // it smaller rather than cutting it.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ClayTag(
                        Text(
                          moved,
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        icon: Icon(switch (d.trend!) {
                          RawStatTrend.up => LucideIcons.arrowUp,
                          RawStatTrend.down => LucideIcons.arrowDown,
                          RawStatTrend.flat => LucideIcons.minus,
                        }),
                        tone: switch (d.sentiment) {
                          RawStatSentiment.positive => ClayTagTone.success,
                          RawStatSentiment.negative => ClayTagTone.danger,
                          RawStatSentiment.neutral => ClayTagTone.neutral,
                        },
                      ),
                    ),
                  if (d.comparison case final words?) Text(words, style: quiet),
                ],
              ),
            if (d.history.isNotEmpty)
              LimitedBox(
                maxWidth: 160,
                child: ClaySparkline(
                  values: d.history,
                  semanticLabel: historySummary ?? label,
                  height: 32,
                  // On a card that is a button, a tap is the card's.
                  interaction: onPressed == null
                      ? RawChartInteraction.tapAndDrag
                      : RawChartInteraction.hoverOnly,
                ),
              ),
            if (d.footnote case final note?) Text(note, style: quiet),
          ],
        );
      },
    );
    final card = ClayCard(
      onTap: onPressed,
      color: color,
      style: style,
      child: stat,
    );
    // A card that is a button says the stat's sentence as its own.
    return onPressed == null ? card : MergeSemantics(child: card);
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
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}
