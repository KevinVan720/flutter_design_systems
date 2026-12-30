import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../theme.dart';
import '../card/card.dart';

export 'package:ui_core/ui_core.dart' show RawStatGroup, RawStatTrend;

/// An important number with its label, such as "1,240 permits". It can show how
/// the number has changed and a small line of its history.
///
/// When [label] or [value] isn't a [Text], set [semanticLabel] or
/// [semanticValue]; without them [change], [history] and [onPressed] have no
/// effect.
///
/// Put several into a `RawStatGroup`, so that their numbers have the same size.
///
/// ```dart
/// CivicKeyFigure(
///   label: Text('Permits issued this year'),
///   value: Text('1,240'),
///   change: '8%',
///   trend: RawStatTrend.up,
///   comparison: 'vs last year',
///   detail: Text('To 31 October 2026'),
/// )
/// ```
class CivicKeyFigure extends StatelessWidget {
  /// The number [value] with [label].
  const CivicKeyFigure({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.semanticValue,
    this.style,
    this.semanticLabel,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.history,
    this.historySummary,
    this.onPressed,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What the number counts.
  final Widget label;

  /// The number, such as "1,240". It shrinks when it doesn't fit.
  final Widget value;

  /// A line under the number, such as its date and source.
  final Widget? detail;

  /// What a screen reader says for [value]; its text when null.
  final String? semanticValue;

  /// Its style, over [CivicThemeData.keyFigureStyle].
  ///
  /// Uses only `foreground` and `textStyle`.
  final CivicStyle? style;

  /// The name for a screen reader; the text of [label] when null.
  final String? semanticLabel;

  /// How much it has changed, without a sign, such as "8%"; null shows no
  /// change. Needs a [trend].
  final String? change;

  /// Whether it went up, went down or stayed.
  final RawStatTrend? trend;

  /// Whether it is good when the number goes up; false for something like
  /// complaints.
  final bool increaseIsPositive;

  /// What it is compared with, such as "vs last year".
  final String? comparison;

  /// Earlier values for a small line, the oldest first; null shows none.
  final List<double>? history;

  /// A text about the line for a screen reader, such as "rising for 6 months".
  final String? historySummary;

  /// Called when pressed. It is then a card; null makes it no button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.keyFigureStyle], const {});
    final more = detail;
    final figure = text.headingXL
        .copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
          color: so.foregroundColor ?? t.textPrimary,
        )
        .merge(so.textStyle);
    final name = semanticLabel ?? civicTextOf(label);
    final said = semanticValue ?? civicTextOf(value);
    if (name == null || said == null) {
      // As before 5.2.0: one line of the words it has.
      return Semantics(
        container: true,
        label: [
          ?civicTextOf(label),
          semanticValue ?? civicTextOf(value),
          ?civicTextOf(more),
        ].nonNulls.join(', '),
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: CivicSpacing.s4,
          children: [
            civicText(label, text.body.copyWith(color: t.textSecondary)),
            civicText(value, figure),
            if (more != null)
              civicText(more, text.bodySmall.copyWith(color: t.textSecondary)),
          ],
        ),
      );
    }
    final stat = RawStat(
      label: name,
      value: said,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      history: history,
      historySummary: historySummary,
      footnote: more == null ? null : civicTextOf(more),
      builder: (context, d) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s4,
        children: [
          civicText(label, text.body.copyWith(color: t.textSecondary)),
          RawStatValue(fit: true, child: civicText(value, figure)),
          if (d.signedChange != null || d.comparison != null)
            Wrap(
              spacing: CivicSpacing.s8,
              runSpacing: CivicSpacing.s4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (d.signedChange case final moved?)
                  _Change(
                    words: moved,
                    trend: d.trend!,
                    sentiment: d.sentiment,
                  ),
                if (d.comparison case final words?)
                  Text(
                    words,
                    style: text.bodySmall.copyWith(color: t.textSecondary),
                  ),
              ],
            ),
          if (d.history.isNotEmpty)
            SizedBox(
              height: 32,
              width: double.infinity,
              child: CustomPaint(
                painter: _Trace(
                  values: d.history,
                  color: t.action,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
          if (more != null)
            civicText(more, text.bodySmall.copyWith(color: t.textSecondary)),
        ],
      ),
    );
    if (onPressed == null) return stat;
    // A card round the figure says the figure's sentence as its own.
    // The card's words are the figure's: it is merged with the stat, which
    // names it, so the card adds none of its own.
    return MergeSemantics(
      child: CivicCard(onPressed: onPressed, semanticLabel: '', child: stat),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('value', value))
      ..add(DiagnosticsProperty<Widget>('detail', detail, defaultValue: null))
      ..add(DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null))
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
        FlagProperty(
          'pressable',
          value: onPressed != null,
          ifTrue: 'pressable',
        ),
      );
  }
}

// The change: its arrow and the signed figure, bold, in the success colour
// for good news, the danger colour for bad, the text colour when it held.
class _Change extends StatelessWidget {
  const _Change({
    required this.words,
    required this.trend,
    required this.sentiment,
  });

  final String words;
  final RawStatTrend trend;
  final RawStatSentiment sentiment;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final ink = switch (sentiment) {
      RawStatSentiment.positive => t.success,
      RawStatSentiment.negative => t.danger,
      RawStatSentiment.neutral => t.textPrimary,
    };
    final style = context.civicText.body.copyWith(
      color: ink,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CivicSpacing.s4,
      children: [
        Icon(
          switch (trend) {
            RawStatTrend.up => LucideIcons.arrowUp,
            RawStatTrend.down => LucideIcons.arrowDown,
            RawStatTrend.flat => LucideIcons.minus,
          },
          size: MediaQuery.textScalerOf(context).scale(18),
          color: ink,
        ),
        Flexible(child: Text(words, style: style)),
      ],
    );
  }
}

// The history as a line in the action colour across the width, oldest at
// the reading start, now marked with a dot.
class _Trace extends CustomPainter {
  const _Trace({required this.values, required this.color, required this.rtl});

  final List<double> values;
  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    const inset = 4.0;
    Offset at(int i) {
      final f = values.length == 1 ? 1.0 : i / (values.length - 1);
      final x = inset + (size.width - inset * 2) * (rtl ? 1 - f : f);
      final y =
          inset + (size.height - inset * 2) * (1 - (values[i] - lo) / span);
      return Offset(x, y);
    }

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    canvas
      ..drawPath(
        line,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(at(values.length - 1), 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Trace old) =>
      !listEquals(old.values, values) || old.color != color || old.rtl != rtl;
}
