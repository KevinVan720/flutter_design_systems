/// [ApplianceStat], a panel with a number.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart';
import 'display.dart';
import 'lists.dart';
import 'material.dart';
import 'shared/window.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawStatGroup, RawStatTrend, RawStatValuePart;

/// A number with its [label] on a panel, as for the revenue of a month. It can
/// show the [change] with an arrow and a light, a [comparison], a small chart
/// of its [history] and a [footnote].
///
/// With [onPressed] the panel can be pressed. A screen reader reads all as one
/// sentence.
///
/// In a [RawStatGroup] several have numbers of one size; in a [Row], use
/// `CrossAxisAlignment.baseline`.
///
/// ```dart
/// ApplianceStat(label: 'Revenue', value: r'$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class ApplianceStat extends StatelessWidget {
  /// The number [value] with [label].
  const ApplianceStat({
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

  /// The number as text, as "\$12,400".
  final String value;

  /// [value] in parts, whose units are smaller, as "15", "h", "45", "m"; null
  /// shows [value].
  final List<RawStatValuePart>? valueParts;

  /// How much it changed, without a sign, as "12%"; null shows no change.
  final String? change;

  /// Whether it rose, fell or stayed; needed with [change].
  final RawStatTrend? trend;

  /// Whether it is good when the number rises; false for one that should be
  /// low, as delays.
  final bool increaseIsPositive;

  /// What the change is compared with, as "vs last month".
  final String? comparison;

  /// The last values for a small chart, the oldest first; null shows none.
  final List<double>? history;

  /// The chart as text for a screen reader, as "rising for 6 weeks".
  final String? historySummary;

  /// A line below, as "Updated 5 min ago".
  final String? footnote;

  /// An icon before the label.
  final Widget? icon;

  /// Called when the panel is pressed; null for one that can't be pressed.
  final VoidCallback? onPressed;

  /// The style of the panel, as in [AppliancePanel.style].
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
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
        final figure = type.display.copyWith(
          color: c.onDisplay,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: ApplianceSpacing.small,
          children: [
            Row(
              spacing: ApplianceSpacing.small,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(size: 16, color: c.textMuted),
                    child: icon,
                  ),
                Expanded(
                  child: Text(
                    upperCaseFor(d.label, Localizations.maybeLocaleOf(context)),
                    semanticsLabel: d.label,
                    style: type.legend,
                  ),
                ),
              ],
            ),
            // The readout window, as wide as the plate.
            SizedBox(
              width: double.infinity,
              child: ApplianceSurface(
                decoration: applianceWindowDecoration(
                  theme,
                  ApplianceSurfaceDecoration.well(
                    c,
                    fill: c.display,
                    radius: theme.radiusWell,
                  ),
                ),
                child: applianceWindowFigures(
                  theme,
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ApplianceSpacing.medium,
                      vertical: ApplianceSpacing.small,
                    ),
                    child: RawStatValue(
                      fit: true,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            for (final part in d.valueParts)
                              TextSpan(
                                text: part.text,
                                style: part.isUnit
                                    ? type.heading.copyWith(
                                        color: c.onDisplay.withValues(
                                          alpha: .76,
                                        ),
                                      )
                                    : null,
                              ),
                          ],
                        ),
                        maxLines: 1,
                        softWrap: false,
                        style: figure,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (d.signedChange != null || d.comparison != null)
              Wrap(
                spacing: ApplianceSpacing.small,
                runSpacing: ApplianceSpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    ApplianceTag(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: ApplianceSpacing.nudge,
                        children: [
                          Icon(switch (d.trend!) {
                            RawStatTrend.up => LucideIcons.arrowUp,
                            RawStatTrend.down => LucideIcons.arrowDown,
                            RawStatTrend.flat => LucideIcons.minus,
                          }, size: MediaQuery.textScalerOf(context).scale(12)),
                          Flexible(
                            child: Text(
                              moved,
                              style: const TextStyle(
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                      tone: switch (d.sentiment) {
                        RawStatSentiment.positive => ApplianceTagTone.ready,
                        RawStatSentiment.negative => ApplianceTagTone.danger,
                        RawStatSentiment.neutral => ApplianceTagTone.neutral,
                      },
                    ),
                  if (d.comparison case final words?)
                    Text(words, style: type.secondary),
                ],
              ),
            if (d.history.isNotEmpty)
              LayoutBuilder(
                builder: (context, room) => ApplianceSparkline(
                  values: d.history,
                  semanticLabel: historySummary ?? '',
                  width: room.maxWidth.isFinite ? room.maxWidth : 160,
                  height: 28,
                ),
              ),
            if (d.footnote case final note?) Text(note, style: type.secondary),
          ],
        );
      },
    );
    final plate = AppliancePanel(onTap: onPressed, style: style, child: stat);
    // A button round the stat says the stat's sentence as its own.
    return onPressed == null ? plate : MergeSemantics(child: plate);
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}
