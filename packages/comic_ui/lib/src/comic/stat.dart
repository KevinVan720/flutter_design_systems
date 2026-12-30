/// The stat.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'chart.dart' show ComicSparkline;
import 'component_themes.dart';
import 'frames.dart' show ComicCaption, ComicPanel, ComicSpeaker;
import 'knobs.dart' show ComicSpace;
import 'parts/lettering.dart' show comicDisplayFor;
import 'parts/whole_words.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawStatGroup, RawStatTrend, RawStatValuePart;

/// A number with a label, as on a dashboard. It can also show its change and a
/// small chart.
///
/// Put several in a [RawStatGroup], so that their numbers have the same size.
///
/// ```dart
/// ComicStat(label: 'Revenue', value: '\$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class ComicStat extends StatelessWidget {
  /// The number [value] with [label].
  const ComicStat({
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
    this.captionTone = ComicSpeaker.narrator,
    this.onPressed,
    this.style,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What it counts: "Revenue".
  final String label;

  /// The number as text.
  final String value;

  /// The number in parts, with smaller units ("15" "h" " 45" "m"); null shows
  /// [value] as it is.
  final List<RawStatValuePart>? valueParts;

  /// How much it changed, without a sign. It needs a [trend], which gives the
  /// sign and the arrow.
  final String? change;

  /// Whether it went up, went down or stayed the same.
  final RawStatTrend? trend;

  /// Whether more is good; false for costs or errors. It sets the colour of the
  /// [change].
  final bool increaseIsPositive;

  /// What the [change] is compared with, such as "than last week".
  final String? comparison;

  /// The earlier values, with the oldest first, for a small chart.
  final List<double>? history;

  /// A sentence about the [history], for a screen reader.
  final String? historySummary;

  /// A note below it.
  final String? footnote;

  /// The colour of the label's box.
  final ComicSpeaker captionTone;

  /// Called when pressed; null when the card isn't a button.
  final VoidCallback? onPressed;

  /// Its style, as in [ComicPanel.style].
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final type = t.type;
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
        final figure = comicDisplayFor(
          d.value,
          type.section,
          locale: Localizations.maybeLocaleOf(context),
        ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: ComicSpace.close,
          children: [
            // The narrator's caption box, boxed on its four sides. In a column
            // too narrow for its widest word at large text the box is set
            // smaller rather than break the word.
            ComicWholeWords(
              child: ComicCaption(Text(d.label), tone: captionTone, free: true),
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
                            ? TextStyle(fontSize: type.item.fontSize)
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
                spacing: ComicSpace.close,
                runSpacing: ComicSpace.tight,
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
                      style: type.small.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            if (d.history.isNotEmpty)
              LimitedBox(
                maxWidth: 120,
                child: ComicSparkline(
                  semanticLabel: historySummary ?? label,
                  values: d.history,
                  width: double.infinity,
                  height: 32,
                ),
              ),
            if (d.footnote case final note?)
              Text(note, style: type.meta.copyWith(color: c.textSecondary)),
          ],
        );
      },
    );
    final panel = ComicPanel(style: style, onPressed: onPressed, child: stat);
    // A panel that is a button says the stat's sentence as its own.
    return onPressed == null ? panel : MergeSemantics(child: panel);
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
      ..add(
        EnumProperty<ComicSpeaker>(
          'captionTone',
          captionTone,
          defaultValue: ComicSpeaker.narrator,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

// The change: its arrow and the signed figure, bold, in the success tone for
// good news, the danger tone for bad, the text colour when it held.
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
    final t = ComicTheme.of(context);
    final c = t.colors;
    final ink = switch (sentiment) {
      RawStatSentiment.positive => c.tones.success,
      RawStatSentiment.negative => c.tones.danger,
      RawStatSentiment.neutral => c.text,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ComicSpace.tight,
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
        Flexible(
          child: Text(
            words,
            style: t.type.data.copyWith(
              color: ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
