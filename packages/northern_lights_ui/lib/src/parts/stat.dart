import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'sparkline.dart';

/// Whether a number went up, went down or stayed the same.
///
/// {@category Charts}
typedef AuroraStatTrend = RawStatTrend;

/// Gives several [AuroraStat]s beside each other the same text size for their
/// numbers.
///
/// ```dart
/// AuroraStatGroup(
///   child: Row(
///     children: [Expanded(child: hours), Expanded(child: visits)],
///   ),
/// )
/// ```
///
/// {@category Charts}
typedef AuroraStatGroup = RawStatGroup;

/// A number with its name, how it has changed, and its last values as a line.
/// Put several beside each other into an [AuroraStatGroup].
///
/// ```dart
/// AuroraStat(
///   label: 'Visits',
///   value: '1,284',
///   change: '12%',
///   trend: AuroraStatTrend.up,
///   comparison: 'than last week',
///   history: const [820, 940, 910, 1080, 1190, 1284],
/// )
/// ```
///
/// {@category Charts}
class AuroraStat extends StatelessWidget {
  /// The number [value], called [label].
  const AuroraStat({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.footnote,
    this.history,
    this.historySummary,
    this.style,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// The name of the number.
  final String label;

  /// The number as text.
  final String value;

  /// How much it has changed, without a plus or a minus: those come from
  /// [trend].
  final String? change;

  /// Whether it went up or down.
  final AuroraStatTrend? trend;

  /// Whether going up is good; false for costs or errors.
  final bool increaseIsPositive;

  /// What it is compared with, such as "last week".
  final String? comparison;

  /// A note below it.
  final String? footnote;

  /// The last values, the oldest first, shown as a line.
  final List<double>? history;

  /// The description of that line for a screen reader.
  final String? historySummary;

  /// Its style, over [AuroraThemeData.statStyle]: the text, with
  /// [AuroraStyle.textStyle] for the number, and the space around it.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).statStyle,
    ], const {});
    final c = part.colors;
    final text = part.theme.textTheme;
    final quiet = text.secondary.copyWith(color: part.ink(c.inkMuted));
    return RawStat(
      label: label,
      value: value,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      footnote: footnote,
      history: history,
      historySummary: historySummary,
      builder: (context, s) {
        final moved = s.signedChange;
        final tone = switch (s.sentiment) {
          RawStatSentiment.positive => c.success,
          RawStatSentiment.negative => c.danger,
          RawStatSentiment.neutral => c.inkMuted,
        };
        final figure = part.text(text.headline, part.ink(c.ink));
        return Padding(
          padding: part.padding(EdgeInsets.zero),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.label, style: quiet),
              const SizedBox(height: 3),
              // A figure too long for its place steps down whole.
              RawStatValue(
                fit: true,
                child: Text.rich(
                  TextSpan(
                    children: [
                      for (final p in s.valueParts)
                        TextSpan(
                          text: p.text,
                          style: p.isUnit
                              ? text.heading.copyWith(color: quiet.color)
                              : null,
                        ),
                    ],
                  ),
                  style: figure,
                  maxLines: 1,
                ),
              ),
              if (moved != null || s.comparison != null) ...[
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (moved != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (s.trend != AuroraStatTrend.flat) ...[
                            AuroraIcon(
                              s.trend == AuroraStatTrend.up
                                  ? AuroraIcons.arrowUp
                                  : AuroraIcons.arrowDown,
                              size: 13,
                              color: tone,
                            ),
                            const SizedBox(width: 3),
                          ],
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                moved,
                                style: text.secondary.copyWith(
                                  color: tone,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (s.comparison != null) Text(s.comparison!, style: quiet),
                  ],
                ),
              ],
              if (s.history.length > 1) ...[
                const SizedBox(height: 12),
                AuroraSparkline(values: s.history, width: null, height: 34),
              ],
              if (s.footnote != null) ...[
                const SizedBox(height: 8),
                Text(
                  s.footnote!,
                  style: text.caption.copyWith(color: part.ink(c.inkMuted)),
                ),
              ],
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
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(EnumProperty<AuroraStatTrend>('trend', trend, defaultValue: null))
      ..add(
        FlagProperty(
          'increaseIsPositive',
          value: increaseIsPositive,
          ifFalse: 'less is good',
        ),
      )
      ..add(StringProperty('comparison', comparison, defaultValue: null))
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
