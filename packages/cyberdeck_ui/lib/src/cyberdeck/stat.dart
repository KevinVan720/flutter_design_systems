/// [CyberdeckStat], a card with one number.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show CyberdeckSparkline;
import 'label.dart';
import 'lists.dart' show CyberdeckCard, CyberdeckTag, CyberdeckTagTone;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawStatGroup, RawStatTrend, RawStatValuePart;

/// A card with one number, such as the sales of a month, how it changed and an
/// optional small line of its [history].
///
/// A long number gets smaller to fit. Put several beside each other into a
/// [RawStatGroup], which gives their numbers one size. Units that are smaller
/// than the number go into [valueParts].
///
/// ```dart
/// CyberdeckStat(label: 'Revenue', value: '\$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class CyberdeckStat extends StatelessWidget {
  /// A card with the number [value] of [label].
  const CyberdeckStat({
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
    this.hero = false,
    this.onPressed,
    this.style,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What the number is.
  final String label;

  /// The number as text.
  final String value;

  /// The number in pieces, with smaller units, such as "15", "h", " 45" and
  /// "m"; null shows [value].
  final List<RawStatValuePart>? valueParts;

  /// How much it changed, without a sign, such as "12%".
  final String? change;

  /// Whether it went up or down, for [change].
  final RawStatTrend? trend;

  /// Whether up is good. Set it to false for something like refunds.
  final bool increaseIsPositive;

  /// What the change is compared with, such as "vs last month".
  final String? comparison;

  /// Earlier values for a small line, the oldest first.
  final List<double>? history;

  /// What the line shows, for a screen reader, such as "rising for 6 months".
  final String? historySummary;

  /// A line at the bottom, such as "Updated 5 min ago".
  final String? footnote;

  /// Whether it is the most important number of a page, as
  /// [CyberdeckCard.hero].
  final bool hero;

  /// Called when the card is pressed; null for a card that can't be.
  final VoidCallback? onPressed;

  /// The style of the card, as [CyberdeckCard.style].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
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
        final ink = DefaultTextStyle.of(context).style.color;
        final figure = type.figure.copyWith(
          color: ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final quiet = type.secondary.copyWith(color: c.textMuted);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: CyberdeckSpacing.small,
          children: [
            cyberdeckCaps(
              context,
              Text(d.label, style: type.caption.copyWith(color: c.textMuted)),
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
                spacing: CyberdeckSpacing.small,
                runSpacing: CyberdeckSpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    // A column too narrow for the tag at large text sets
                    // it smaller rather than cutting it.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: CyberdeckTag(
                        label: Text(
                          moved,
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        tone: switch (d.sentiment) {
                          RawStatSentiment.positive => CyberdeckTagTone.success,
                          RawStatSentiment.negative => CyberdeckTagTone.danger,
                          RawStatSentiment.neutral => CyberdeckTagTone.neutral,
                        },
                      ),
                    ),
                  if (d.comparison case final words?) Text(words, style: quiet),
                ],
              ),
            if (d.history.isNotEmpty)
              LimitedBox(
                maxWidth: 160,
                child: CyberdeckSparkline(
                  values: d.history,
                  semanticLabel: historySummary ?? label,
                  width: double.infinity,
                  height: 32,
                  // On a card that is a button, a tap is the card's.
                  interaction: onPressed == null
                      ? RawChartInteraction.tapAndDrag
                      : RawChartInteraction.hoverOnly,
                ),
              ),
            if (d.footnote case final note?)
              Text(note, style: type.mono.copyWith(color: c.textMuted)),
          ],
        );
      },
    );
    final card = CyberdeckCard(
      hero: hero,
      onTap: onPressed,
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
      ..add(
        IterableProperty<RawStatValuePart>(
          'valueParts',
          valueParts,
          defaultValue: null,
        ),
      )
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
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      )
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(FlagProperty('hero', value: hero, ifTrue: 'hero'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}
