import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'sparkline.dart';

/// Which way a figure moved.
///
/// {@category Charts}
typedef SpectrumStatTrend = RawStatTrend;

/// Stats beside each other whose figures are drawn in one size: as small as
/// the one that needs it most.
///
/// ```dart
/// SpectrumStatGroup(
///   child: Row(
///     children: [Expanded(child: hours), Expanded(child: visits)],
///   ),
/// )
/// ```
///
/// {@category Charts}
typedef SpectrumStatGroup = RawStatGroup;

/// One figure with its name, how it moved, and its last values as a line.
///
/// Stats beside each other go in a [SpectrumStatGroup]: their figures are drawn
/// in one size, where each alone shrinks to its own tile.
///
/// ```dart
/// SpectrumStat(
///   label: 'Visits',
///   value: '1,284',
///   change: '12%',
///   trend: SpectrumStatTrend.up,
///   comparison: 'than last week',
///   history: const [820, 940, 910, 1080, 1190, 1284],
/// )
/// ```
///
/// {@category Charts}
class SpectrumStat extends StatelessWidget {
  /// The figure [value] named [label].
  const SpectrumStat({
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
  final SpectrumStatTrend? trend;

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

  /// Its look over [SpectrumThemeData.statStyle]: the words
  /// ([SpectrumStyle.textStyle] is the figure's) and the room round them.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).statStyle,
    ], const {});
    final c = part.colors;
    final text = part.type;
    final quiet = text.ui.s.copyWith(color: part.ink(c.subdued));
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
          RawStatSentiment.positive => c.positive[900],
          RawStatSentiment.negative => c.negative[900],
          RawStatSentiment.neutral => c.subdued,
        };
        final figure = part.text(text.heading.l, part.ink(c.heading));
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
                              ? text.title.m.copyWith(color: quiet.color)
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
                RawWrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (moved != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (s.trend != SpectrumStatTrend.flat) ...[
                            RotatedBox(
                              quarterTurns: s.trend == SpectrumStatTrend.up
                                  ? 3
                                  : 1,
                              child: SpectrumMark(
                                SpectrumMarks.arrow100,
                                width: part.px(10),
                                color: tone,
                              ),
                            ),
                            const SizedBox(width: 3),
                          ],
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                moved,
                                style: text.ui.s.copyWith(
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
                SpectrumSparkline(values: s.history, width: null, height: 34),
              ],
              if (s.footnote != null) ...[
                const SizedBox(height: 8),
                Text(
                  s.footnote!,
                  style: text.ui.xs.copyWith(color: part.ink(c.subdued)),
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
      ..add(EnumProperty<SpectrumStatTrend>('trend', trend, defaultValue: null))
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
