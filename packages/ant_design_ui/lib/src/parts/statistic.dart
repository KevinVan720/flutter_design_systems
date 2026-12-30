import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Whether a number went up, went down or stayed the same.
///
/// {@category Data}
typedef AntTrend = RawStatTrend;

/// A group of [AntStatistic]s whose numbers all have the same size.
///
/// ```dart
/// AntStatisticGroup(
///   child: Row(
///     children: [Expanded(child: hours), Expanded(child: visits)],
///   ),
/// )
/// ```
///
/// {@category Data}
typedef AntStatisticGroup = RawStatGroup;

/// A large number with its title, and how it changed.
///
/// A long number shrinks to fit. Put several in an [AntStatisticGroup], so that
/// they all have the same size.
///
/// ```dart
/// const AntStatistic(
///   title: 'Hours this week',
///   value: '1,128',
///   change: '12 %',
///   trend: AntTrend.up,
///   comparison: 'than last week',
/// )
/// ```
///
/// {@category Data}
class AntStatistic extends StatelessWidget {
  /// The number [value] with [title].
  const AntStatistic({
    super.key,
    required this.title,
    required this.value,
    this.prefix,
    this.suffix,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.style,
    this.child,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// The title.
  final String title;

  /// The number as text.
  final String value;

  /// What is before the number, such as an icon or a currency.
  final Widget? prefix;

  /// Something after the number, such as a unit.
  final Widget? suffix;

  /// How much it changed, without a sign. It needs a [trend], which sets the
  /// arrow.
  final String? change;

  /// Whether it went up, went down or stayed the same.
  final AntTrend? trend;

  /// Whether more is better; false for costs or errors. It sets the colour of
  /// the [change].
  final bool increaseIsPositive;

  /// What the [change] is compared with, such as "than last week".
  final String? comparison;

  /// Its style, over [AntThemeData.statisticStyle]. The text is that of the
  /// number.
  ///
  /// Uses only `foregroundColor`, `textStyle`, `iconColor` and `padding`.
  final AntStyle? style;

  /// What is below the number, such as an [AntSparkline] of the last values.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).statisticStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final quiet = type.base.copyWith(color: c.textTertiary);
    final figure = part.text(
      type.heading3.copyWith(fontWeight: FontWeight.w400, height: 1.5),
      part.ink(c.text),
    );
    final before = prefix, after = suffix, under = child;
    return RawStat(
      label: title,
      value: value,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      builder: (context, s) {
        final moved = s.change;
        final tone = switch (s.sentiment) {
          RawStatSentiment.positive => c.success.base,
          RawStatSentiment.negative => c.error.base,
          RawStatSentiment.neutral => c.textTertiary,
        };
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
                child: AntWords(
                  style: figure,
                  icon: part.iconInk(figure.color!),
                  maxLines: 1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [?before, Text(s.value), ?after],
                  ),
                ),
              ),
              if (moved != null || s.comparison != null)
                Wrap(
                  spacing: part.metrics.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (moved != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4,
                        children: [
                          if (s.trend != AntTrend.flat)
                            AntIcon(
                              s.trend == AntTrend.up
                                  ? AntIcons.arrowUpOutlined
                                  : AntIcons.arrowDownOutlined,
                              size: type.base.fontSize,
                              color: tone,
                            ),
                          Flexible(
                            child: Text(
                              moved,
                              style: type.base.copyWith(color: tone),
                            ),
                          ),
                        ],
                      ),
                    if (s.comparison case final than?) Text(than, style: quiet),
                  ],
                ),
              if (under != null) ...[SizedBox(height: part.metrics.xs), under],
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
      ..add(StringProperty('title', title))
      ..add(StringProperty('value', value))
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
