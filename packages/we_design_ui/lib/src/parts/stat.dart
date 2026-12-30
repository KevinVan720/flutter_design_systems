import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'sparkline.dart';

/// Whether a number went up, went down or stayed the same.
///
/// {@category Charts}
typedef WeStatTrend = RawStatTrend;

/// Several [WeStat]s whose numbers have the same size, so that all of them fit.
///
/// ```dart
/// WeStatGroup(
///   child: Row(
///     children: [Expanded(child: hours), Expanded(child: visits)],
///   ),
/// )
/// ```
///
/// {@category Charts}
typedef WeStatGroup = RawStatGroup;

/// A number with a label, its change and a small chart of its history.
///
/// Put several into a [WeStatGroup], so that their numbers have the same size.
///
/// ```dart
/// WeStat(
///   label: 'Visits',
///   value: '1,284',
///   change: '12%',
///   trend: WeStatTrend.up,
///   comparison: 'than last week',
///   history: const [820, 940, 910, 1080, 1190, 1284],
/// )
/// ```
///
/// {@category Charts}
class WeStat extends StatelessWidget {
  /// The number [value] with [label].
  const WeStat({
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

  /// The label.
  final String label;

  /// The number as text.
  final String value;

  /// How much it changed, without a sign. It needs a [trend], which gives the
  /// sign and the arrow.
  final String? change;

  /// Whether it went up, went down or stayed the same.
  final WeStatTrend? trend;

  /// Whether more is good; false for costs or errors. It sets the colour of the
  /// [change].
  final bool increaseIsPositive;

  /// What the [change] is compared with, such as "than last week".
  final String? comparison;

  /// A note below it.
  final String? footnote;

  /// The earlier values, with the oldest first, for a small chart.
  final List<double>? history;

  /// A sentence about the [history], for a screen reader.
  final String? historySummary;

  /// Its style, over [WeThemeData.statStyle]. `textStyle` is that of the
  /// number.
  ///
  /// Uses only this, `foregroundColor` and `padding`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).statStyle,
    ], const {});
    final c = part.colors;
    final text = part.type;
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
          RawStatSentiment.positive => c.accent,
          RawStatSentiment.negative => c.danger,
          RawStatSentiment.neutral => c.inkMuted,
        };
        final figure = part.text(text.figure, part.ink(c.ink));
        return Padding(
          padding: part.padding(EdgeInsets.zero),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.label, style: quiet),
              const SizedBox(height: 4),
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
                              ? text.body.copyWith(color: quiet.color)
                              : null,
                        ),
                    ],
                  ),
                  style: figure,
                  maxLines: 1,
                ),
              ),
              if (moved != null || s.comparison != null) ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (moved != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (s.trend != WeStatTrend.flat) ...[
                            WeIcon(
                              s.trend == WeStatTrend.up
                                  ? WeIcons.arrowUp
                                  : WeIcons.arrowDown,
                              size: 14,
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
                WeSparkline(values: s.history, width: null, height: 40),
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
      ..add(EnumProperty<WeStatTrend>('trend', trend, defaultValue: null))
      ..add(
        FlagProperty(
          'increaseIsPositive',
          value: increaseIsPositive,
          ifFalse: 'less is good',
        ),
      )
      ..add(StringProperty('comparison', comparison, defaultValue: null))
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
