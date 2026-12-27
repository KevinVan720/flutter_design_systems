import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'sparkline.dart';

/// Which way a figure moved.
///
/// {@category Charts}
typedef BacklitStatTrend = RawStatTrend;

/// One figure with its name, how it moved, and its last values as a line.
///
/// ```dart
/// BacklitStat(
///   label: 'Visits',
///   value: '1,284',
///   change: '12%',
///   trend: BacklitStatTrend.up,
///   comparison: 'than last week',
///   history: const [820, 940, 910, 1080, 1190, 1284],
/// )
/// ```
///
/// {@category Charts}
class BacklitStat extends StatelessWidget {
  /// The figure [value] named [label].
  const BacklitStat({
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

  /// What it counts.
  final String label;

  /// The figure in words.
  final String value;

  /// How much it moved, without a sign: the arrow and the sign come from
  /// [trend].
  final String? change;

  /// Which way it moved.
  final BacklitStatTrend? trend;

  /// Whether more is good: false for costs, faults, waiting.
  final bool increaseIsPositive;

  /// What it moved against.
  final String? comparison;

  /// A note under it.
  final String? footnote;

  /// Its last values, the oldest first, drawn as a line.
  final List<double>? history;

  /// What the line says, for a screen reader.
  final String? historySummary;

  /// Its look over [BacklitThemeData.statStyle]: the words
  /// ([BacklitStyle.textStyle] is the figure's) and the room round them.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).statStyle,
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
        final figure = part.text(
          text.headline.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          part.ink(c.ink),
        );
        return Padding(
          padding: part.padding(EdgeInsets.zero),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.label, style: quiet),
              const SizedBox(height: 4),
              Text.rich(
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
              ),
              if (moved != null || s.comparison != null) ...[
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (moved != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (s.trend != BacklitStatTrend.flat) ...[
                            BacklitIcon(
                              s.trend == BacklitStatTrend.up
                                  ? BacklitIcons.arrowUp
                                  : BacklitIcons.arrowDown,
                              size: 14,
                              color: tone,
                            ),
                            const SizedBox(width: 3),
                          ],
                          Flexible(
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
                        ],
                      ),
                    if (s.comparison != null) Text(s.comparison!, style: quiet),
                  ],
                ),
              ],
              if (s.history.length > 1) ...[
                const SizedBox(height: 14),
                BacklitSparkline(values: s.history, width: null, height: 38),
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
      ..add(EnumProperty<BacklitStatTrend>('trend', trend, defaultValue: null))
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
