/// The stat.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show GlossSparkline;
import 'display.dart' show GlossTag, GlossTagTone;
import 'lists.dart' show GlossCard;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawStatGroup, RawStatTrend, RawStatValuePart;

/// One number on a [GlossCard], with its [label]. It can also show a [change]
/// with its [trend], a [comparison], the [history] as a small chart, and a
/// [footnote]. With [onPressed] the card is a button.
///
/// A long number is made smaller to fit. Put stats that stand side by side in a
/// [RawStatGroup], so that their numbers have one size, in a [Row] aligned by
/// baseline.
///
/// ```dart
/// GlossStat(label: 'Revenue', value: '\$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class GlossStat extends StatelessWidget {
  /// A stat with [value] and [label].
  const GlossStat({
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

  /// What it counts: "Revenue".
  final String label;

  /// The number as text: "\$12,400".
  final String value;

  /// The number in parts, with smaller units ("15" "h" " 45" "m"); null shows
  /// [value] as it is.
  final List<RawStatValuePart>? valueParts;

  /// How much it changed, without a sign ("12%").
  final String? change;

  /// Whether it went up or down; give it with [change].
  final RawStatTrend? trend;

  /// Whether going up is good; false where less is better, as for refunds.
  final bool increaseIsPositive;

  /// What it is compared with ("vs last month").
  final String? comparison;

  /// Past values for a small chart, the oldest first.
  final List<double>? history;

  /// The chart in words for a screen reader ("rising for 6 months").
  final String? historySummary;

  /// A line below it all ("Updated 5 min ago").
  final String? footnote;

  /// An icon before the label.
  final Widget? icon;

  /// Called when pressed; null when the card isn't a button.
  final VoidCallback? onPressed;

  /// Its card's style (see [GlossCard.style]).
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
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
        final figure = type.display.copyWith(
          color: ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final quiet = type.secondary.copyWith(color: c.textSecondary);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: GlossSpacing.small,
          children: [
            Row(
              spacing: GlossSpacing.small,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(
                      size: MediaQuery.textScalerOf(context).scale(18),
                      color: quiet.color,
                    ),
                    child: icon,
                  ),
                Expanded(child: Text(d.label, style: quiet)),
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
                            ? type.title.copyWith(color: ink)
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
                spacing: GlossSpacing.small,
                runSpacing: GlossSpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    // A column too narrow for the tag at large text sets
                    // it smaller rather than cutting it.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: GlossTag(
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
                          RawStatSentiment.positive => GlossTagTone.success,
                          RawStatSentiment.negative => GlossTagTone.danger,
                          RawStatSentiment.neutral => GlossTagTone.neutral,
                        },
                      ),
                    ),
                  if (d.comparison case final words?) Text(words, style: quiet),
                ],
              ),
            if (d.history.isNotEmpty)
              LayoutBuilder(
                builder: (context, room) => GlossSparkline(
                  values: d.history,
                  semanticLabel: historySummary ?? label,
                  width: room.maxWidth.isFinite ? room.maxWidth : 160,
                  height: 32,
                ),
              ),
            if (d.footnote case final note?) Text(note, style: quiet),
          ],
        );
      },
    );
    final card = GlossCard(onTap: onPressed, style: style, child: stat);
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
