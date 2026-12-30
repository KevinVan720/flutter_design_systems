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
typedef NothingStatTrend = RawStatTrend;

/// Stats beside each other whose figures are drawn in one size: as small as
/// the one that needs it most.
///
/// ```dart
/// NothingStatGroup(
///   child: Row(
///     children: [Expanded(child: hours), Expanded(child: visits)],
///   ),
/// )
/// ```
///
/// {@category Charts}
typedef NothingStatGroup = RawStatGroup;

/// One figure with its name, how it moved, and its last values as a line.
///
/// Stats beside each other go in a [NothingStatGroup]: their figures are drawn
/// in one size, where each alone shrinks to its own tile.
///
/// ```dart
/// NothingStat(
///   label: 'Visits',
///   value: '1,284',
///   change: '12%',
///   trend: NothingStatTrend.up,
///   comparison: 'than last week',
///   history: const [820, 940, 910, 1080, 1190, 1284],
/// )
/// ```
///
/// {@category Charts}
class NothingStat extends StatelessWidget {
  /// The figure [value] named [label].
  const NothingStat({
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
  final NothingStatTrend? trend;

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

  /// Its look over [NothingThemeData.statStyle]: the words
  /// ([NothingStyle.textStyle] is the figure's) and the room round them.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).statStyle,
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
          RawStatSentiment.positive => c.success,
          RawStatSentiment.negative => c.dangerText,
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
                          if (s.trend != NothingStatTrend.flat) ...[
                            NothingIcon(
                              s.trend == NothingStatTrend.up
                                  ? NothingIcons.arrowUp
                                  : NothingIcons.arrowDown,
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
                NothingSparkline(values: s.history, width: null, height: 34),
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
      ..add(EnumProperty<NothingStatTrend>('trend', trend, defaultValue: null))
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
