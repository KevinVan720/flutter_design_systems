/// A statistic on a card: [FrostedStat].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../glyphs.dart';
import '../../theme.dart';
import '../../parts/words.dart';
import '../charts/plots.dart' show FrostedSparkline;
import '../marks/marks.dart' show FrostedTag;
import '../structure/structure.dart' show FrostedCard;

export 'package:ui_core/ui_core.dart'
    show RawStatGroup, RawStatTrend, RawStatValuePart;

/// A statistic on a card: a [value] with its [label], and perhaps its [change]
/// with a [trend], a [comparison], a small chart of its [history] and a
/// [footnote].
///
/// A good change is green and a bad one red; for numbers that should fall set
/// [increaseIsPositive] to false. A value that is too long becomes smaller. For
/// several cards side by side use a [RawStatGroup], which gives all values one
/// size.
///
/// A screen reader reads it as one. For numbers in one card use a
/// [FrostedStats].
///
/// ```dart
/// FrostedStat(label: 'Revenue', value: '\$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class FrostedStat extends StatelessWidget {
  /// A statistic with a [value] and a [label].
  const FrostedStat({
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

  /// The label, as "Revenue".
  final String label;

  /// The value as text.
  final String value;

  /// The value in parts, with smaller units, as "15" "h"; null shows the whole
  /// [value].
  final List<RawStatValuePart>? valueParts;

  /// How much it changed, without a sign; null for none.
  final String? change;

  /// The direction of the [change].
  final RawStatTrend? trend;

  /// Whether an increase is good; false for a number that should fall.
  final bool increaseIsPositive;

  /// What it is compared with, as "vs last month".
  final String? comparison;

  /// Earlier values for a small chart, with the current one last; null for
  /// none.
  final List<double>? history;

  /// What a screen reader reads for the chart, as "rising for 6 months".
  final String? historySummary;

  /// The text at the bottom, as "Updated 5 min ago".
  final String? footnote;

  /// The icon before the label.
  final Widget? icon;

  /// Called when the card is pressed; null for a card without an action.
  final VoidCallback? onPressed;

  /// The style of its card ([FrostedCard.style]).
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final type = t.textTheme;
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
        final figure = type.displaySmall.tracked(-0.02).tabular;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: FrostedSpacing.s8,
          children: [
            Row(
              spacing: FrostedSpacing.s6,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(
                      size: MediaQuery.textScalerOf(context).scale(14),
                      color: t.colorScheme.textSecondary,
                    ),
                    child: icon,
                  ),
                Expanded(
                  child: frostedText(context, Text(d.label), type.labelMedium),
                ),
              ],
            ),
            RawStatValue(
              fit: true,
              child: frostedText(
                context,
                Text.rich(
                  TextSpan(
                    children: [
                      for (final part in d.valueParts)
                        TextSpan(
                          text: part.text,
                          style: part.isUnit
                              ? type.stat.copyWith(color: figure.color)
                              : null,
                        ),
                    ],
                  ),
                ),
                figure,
                maxLines: 1,
                softWrap: false,
              ),
            ),
            if (d.signedChange != null || d.comparison != null)
              Wrap(
                spacing: FrostedSpacing.s8,
                runSpacing: FrostedSpacing.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    // A column too narrow for the tag at large text sets
                    // it smaller rather than cutting it.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: FrostedTag(
                        Text(moved),
                        icon: Icon(switch (d.trend!) {
                          RawStatTrend.up => FrostedGlyphs.arrowUp,
                          RawStatTrend.down => FrostedGlyphs.arrowDown,
                          RawStatTrend.flat => LucideIcons.minus,
                        }),
                        tone: switch (d.sentiment) {
                          RawStatSentiment.positive => FrostedTone.success,
                          RawStatSentiment.negative => FrostedTone.danger,
                          RawStatSentiment.neutral => FrostedTone.quiet,
                        },
                      ),
                    ),
                  if (d.comparison case final words?)
                    frostedText(context, Text(words), type.bodyMedium),
                ],
              ),
            if (d.history.isNotEmpty)
              FrostedSparkline(
                d.history,
                label: historySummary ?? label,
                height: 32,
              ),
            if (d.footnote case final note?)
              frostedText(context, Text(note), type.bodySmall),
          ],
        );
      },
    );
    // A tile that is a link says the stat's sentence as its own
    // (FrostedCard merges what stands on it).
    return FrostedCard(onPressed: onPressed, style: style, child: stat);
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
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
