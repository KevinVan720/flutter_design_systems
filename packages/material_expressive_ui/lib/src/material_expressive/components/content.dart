/// Text, numbers with their labels, amounts of money, messages and ratings.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import 'buttons.dart';
import 'chart.dart';
import '../parts/styled_content.dart';
import '../parts/part_style.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/large_icon_button_tokens.g.dart';
import '../internal/tokens/small_icon_button_tokens.g.dart';
import '../internal/tokens/x_large_icon_button_tokens.g.dart';
import '../internal/tokens/x_small_icon_button_tokens.g.dart';
import '../motion.dart';
import '../shape.dart';
import '../spacing.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

// ---------------------------------------------------------------------------
// Text
// ---------------------------------------------------------------------------

/// What a text is for.
enum ExpressiveTextRole {
  /// A number or a short text that leads a page.
  display,

  /// The heading of a page or a section.
  headline,

  /// The title of a row, a card or a dialog.
  title,

  /// Text to read.
  body,

  /// The label of a control, or a small note.
  label,
}

/// The three sizes of each [ExpressiveTextRole].
enum ExpressiveTextSize {
  /// The large size.
  large,

  /// The medium size.
  medium,

  /// The small size.
  small,
}

/// The text style for [role] and [size].
ExpressiveTypeKey expressiveTypeKeyOf(
  ExpressiveTextRole role,
  ExpressiveTextSize size, {
  bool emphasized = false,
}) {
  final name = size.name;
  final key =
      '${role.name}${name[0].toUpperCase()}${name.substring(1)}'
      '${emphasized ? 'Emphasized' : ''}';
  return ExpressiveTypeKey.values.byName(key);
}

/// A text in one of the theme's styles, by its [role] and [size].
///
/// A screen reader reads display, headline and title as headings.
///
/// ```dart
/// ExpressiveText.headline('Morning pages', size: ExpressiveTextSize.small)
/// ```
class ExpressiveText extends StatelessWidget {
  /// The text [data].
  const ExpressiveText(
    this.data, {
    this.role = ExpressiveTextRole.body,
    this.size = ExpressiveTextSize.medium,
    this.emphasized = false,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    super.key,
  });

  /// A number or a short text that leads a page.
  const ExpressiveText.display(
    this.data, {
    this.size = ExpressiveTextSize.medium,
    this.emphasized = false,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    super.key,
  }) : role = ExpressiveTextRole.display;

  /// The heading of a page or a section.
  const ExpressiveText.headline(
    this.data, {
    this.size = ExpressiveTextSize.medium,
    this.emphasized = false,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    super.key,
  }) : role = ExpressiveTextRole.headline;

  /// The title of a row, a card or a dialog.
  const ExpressiveText.title(
    this.data, {
    this.size = ExpressiveTextSize.medium,
    this.emphasized = false,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    super.key,
  }) : role = ExpressiveTextRole.title;

  /// Text to read.
  const ExpressiveText.body(
    this.data, {
    this.size = ExpressiveTextSize.medium,
    this.emphasized = false,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    super.key,
  }) : role = ExpressiveTextRole.body;

  /// A label or a small note.
  const ExpressiveText.label(
    this.data, {
    this.size = ExpressiveTextSize.medium,
    this.emphasized = false,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    super.key,
  }) : role = ExpressiveTextRole.label;

  /// The text.
  final String data;

  /// What it is for.
  final ExpressiveTextRole role;

  /// The size.
  final ExpressiveTextSize size;

  /// Whether it stands out, with heavier letters.
  final bool emphasized;

  /// The colour; when null, that of the text around it.
  final Color? color;

  /// How the lines are aligned.
  final TextAlign? textAlign;

  /// The most lines; null for no limit.
  final int? maxLines;

  /// What happens to text that doesn't fit.
  final TextOverflow? overflow;

  /// Whether long lines wrap.
  final bool? softWrap;

  /// What a screen reader reads in place of the text.
  final String? semanticsLabel;

  /// The style from the theme.
  ExpressiveTypeKey get typeKey =>
      expressiveTypeKeyOf(role, size, emphasized: emphasized);

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final ink =
        color ??
        DefaultTextStyle.of(context).style.color ??
        theme.colors.onSurface;
    final text = Text(
      data,
      style: theme.type.of(typeKey).copyWith(color: ink),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
    );
    final heading =
        role == ExpressiveTextRole.display ||
        role == ExpressiveTextRole.headline ||
        role == ExpressiveTextRole.title;
    return heading ? Semantics(header: true, child: text) : text;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('data', data))
      ..add(
        EnumProperty<ExpressiveTextRole>(
          'role',
          role,
          defaultValue: ExpressiveTextRole.body,
        ),
      )
      ..add(
        EnumProperty<ExpressiveTextSize>(
          'size',
          size,
          defaultValue: ExpressiveTextSize.medium,
        ),
      )
      ..add(FlagProperty('emphasized', value: emphasized, ifTrue: 'emphasized'))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextAlign?>(
          'textAlign',
          textAlign,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextOverflow?>(
          'overflow',
          overflow,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool?>('softWrap', softWrap, defaultValue: null),
      )
      ..add(
        StringProperty('semanticsLabel', semanticsLabel, defaultValue: null),
      );
  }
}

// ---------------------------------------------------------------------------
// Icon
// ---------------------------------------------------------------------------

/// The sizes of icons.
enum ExpressiveIconSize {
  /// 20, for rows with little room.
  small(ExpressiveXSmallIconButtonTokens.iconSize),

  /// 24, the usual size.
  medium(ExpressiveSmallIconButtonTokens.iconSize),

  /// 32.
  large(ExpressiveLargeIconButtonTokens.iconSize),

  /// 40, for an empty page.
  extraLarge(ExpressiveXLargeIconButtonTokens.iconSize);

  const ExpressiveIconSize(this.dimension);

  /// The size.
  final double dimension;
}

// ---------------------------------------------------------------------------
// Counter and stat
// ---------------------------------------------------------------------------

/// A number that counts to its new [value] when it changes.
///
/// ```dart
/// ExpressiveCounter(steps, style: context.expressiveTheme.type.displaySmall)
/// ```
class ExpressiveCounter extends StatelessWidget {
  /// The number [value].
  const ExpressiveCounter(
    this.value, {
    required this.style,
    this.format,
    this.fractionDigits = 0,
    this.semanticsLabel,
    super.key,
  });

  /// The number.
  final num value;

  /// The text style.
  final TextStyle style;

  /// Writes the number, such as with a unit; in the user's language when null.
  final String Function(num value)? format;

  /// The number of decimals.
  final int fractionDigits;

  /// What a screen reader reads; the number when null.
  final String? semanticsLabel;

  num _rounded(double step) => fractionDigits == 0
      ? step.round()
      : double.parse(step.toStringAsFixed(fractionDigits));

  String _render(BuildContext context, num step) =>
      format?.call(step) ??
      RawWidgetsLocalizations.of(context)
          .formatDecimal(step, fractionDigits: fractionDigits);

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsLabel ?? _render(context, _rounded(value.toDouble())),
    child: ExcludeSemantics(
      child: ExpressiveSpringValue(
        value: value.toDouble(),
        motion: ExpressiveMotionKey.slowEffects,
        builder: (context, step, _) => Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _render(context, _rounded(step)),
              style: style,
              maxLines: 1,
            ),
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(DiagnosticsProperty<TextStyle>('style', style))
      ..add(
        ObjectFlagProperty<String Function(num value)?>.has('format', format),
      )
      ..add(IntProperty('fractionDigits', fractionDigits, defaultValue: 0))
      ..add(
        StringProperty('semanticsLabel', semanticsLabel, defaultValue: null),
      );
  }
}

/// Whether a number went up, went down or stayed the same.
enum ExpressiveTrend {
  /// It went up.
  up,

  /// It went down.
  down,

  /// It stayed the same.
  flat,
}

/// The size of the number of an [ExpressiveStat].
enum ExpressiveStatSize {
  /// For a row or many beside each other.
  small(ExpressiveTextRole.title, ExpressiveTextSize.large),

  /// For a dashboard. The default.
  medium(ExpressiveTextRole.headline, ExpressiveTextSize.medium),

  /// For the most important number of a page.
  large(ExpressiveTextRole.display, ExpressiveTextSize.small);

  const ExpressiveStatSize(this.role, this.size);

  /// What the text of the number is for.
  final ExpressiveTextRole role;

  /// The size of its text.
  final ExpressiveTextSize size;
}

/// A number with a label, as on a dashboard. It can also show its change and a
/// small chart.
///
/// Put several in a [RawStatGroup], so that their numbers have the same size.
///
/// ```dart
/// ExpressiveStat(label: Text('Pages this week'), value: 42, supporting: Text('+6 from last week'), trend: ExpressiveTrend.up)
/// ```
class ExpressiveStat extends StatelessWidget {
  /// The number [value] with [label].
  const ExpressiveStat({
    required this.label,
    required this.value,
    this.format,
    this.fractionDigits = 0,
    this.supporting,
    this.trend,
    this.icon,
    this.size = ExpressiveStatSize.medium,
    this.emphasized = false,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.unit,
    this.change,
    this.increaseIsPositive = true,
    this.footnote,
    this.history,
    this.historySummary,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.statTheme].
  ///
  /// `textStyle` and `foregroundColor` are for the number. Doesn't use
  /// `overlayColor`, `iconSize` and `motion`.
  final ExpressiveComponentThemeData? style;

  /// What the number is.
  final Widget label;

  /// The number.
  final num value;

  /// Writes the number; in the user's language when null.
  final String Function(num value)? format;

  /// The number of decimals.
  final int fractionDigits;

  /// A line below the number, such as what it is compared with.
  final Widget? supporting;

  /// Whether it went up, went down or stayed the same. It sets the icon and the
  /// colour of the line below.
  final ExpressiveTrend? trend;

  /// An icon before the label.
  final Widget? icon;

  /// The size of the number.
  final ExpressiveStatSize size;

  /// Whether the number stands out, with heavier letters.
  final bool emphasized;

  /// How the lines are aligned.
  final CrossAxisAlignment crossAxisAlignment;

  /// The unit after the number, with its space, such as `' h'`.
  final String? unit;

  /// How much it changed, without a sign, such as `'12%'`. It needs a [trend].
  final String? change;

  /// Whether more is good; false for costs or errors. It sets the colour of the
  /// [change].
  final bool increaseIsPositive;

  /// A note below it.
  final String? footnote;

  /// The earlier values, with the oldest first, for a small chart.
  final List<double>? history;

  /// A sentence about the [history], for a screen reader.
  final String? historySummary;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    final quiet = colors.onSurfaceVariant;
    final glyph = icon;
    final line = supporting;
    final trendGlyph = switch (trend) {
      ExpressiveTrend.up => ExpressiveSymbols.trendingUp,
      ExpressiveTrend.down => ExpressiveSymbols.trendingDown,
      ExpressiveTrend.flat || null => null,
    };
    final rendered =
        format?.call(value) ??
        RawWidgetsLocalizations.of(context)
            .formatDecimal(value, fractionDigits: fractionDigits);
    final labelStyle = theme.type.labelLarge.copyWith(color: quiet);
    final own = ExpressivePartStyle(theme.statTheme, style);
    Widget framed(Widget child) {
      final padding = own.padding;
      return own.paint(
        theme,
        padding == null ? child : Padding(padding: padding, child: child),
      );
    }

    final rawTrend = switch (trend) {
      ExpressiveTrend.up => RawStatTrend.up,
      ExpressiveTrend.down => RawStatTrend.down,
      ExpressiveTrend.flat => RawStatTrend.flat,
      null => null,
    };
    final measure = unit;
    // One node: the label, then the number, its change, the line, the
    // sparkline's phrase and the footnote, in the reader's words.
    return RawStat(
      label: expressiveChildText(label) ?? '',
      value: measure == null ? rendered : '$rendered$measure',
      valueParts: measure == null
          ? null
          : [RawStatValuePart(rendered), RawStatValuePart.unit(measure)],
      change: rawTrend == null ? null : change,
      trend: rawTrend,
      increaseIsPositive: increaseIsPositive,
      comparison: expressiveChildText(line),
      footnote: footnote,
      history: history,
      historySummary: historySummary,
      builder: (context, d) {
        // With a change the news colours the line; without one, the
        // direction does, as Material's trend glyphs read.
        final trendColor = d.change != null
            ? switch (d.sentiment) {
                RawStatSentiment.positive => colors.primary,
                RawStatSentiment.negative => colors.error,
                RawStatSentiment.neutral => quiet,
              }
            : switch (trend) {
                ExpressiveTrend.up => colors.primary,
                ExpressiveTrend.down => colors.error,
                ExpressiveTrend.flat || null => quiet,
              };
        final numberStyle = own.text(
          theme.type.of(
            expressiveTypeKeyOf(size.role, size.size, emphasized: emphasized),
          ),
          color: colors.onSurface,
        );
        final signed = d.signedChange;
        final series = d.history;
        final foot = d.footnote;
        return framed(
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossAxisAlignment,
            spacing: ExpressiveSpacing.s4,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ExpressiveSpacing.s6,
                children: <Widget>[
                  if (glyph != null)
                    expressiveIconChild(
                      glyph,
                      size: ExpressiveIconSize.small.dimension,
                      opticalSize: ExpressiveIconSize.small.dimension,
                      color: quiet,
                    ),
                  Flexible(
                    child: expressiveTextChild(
                      label,
                      style: labelStyle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Flexible(
                    child: RawStatValue(
                      fit: true,
                      child: ExpressiveCounter(
                        value,
                        style: numberStyle,
                        format: format,
                        fractionDigits: fractionDigits,
                      ),
                    ),
                  ),
                  if (measure != null)
                    Text(
                      measure,
                      style: theme.type.titleMedium.copyWith(color: quiet),
                    ),
                ],
              ),
              if (line != null || signed != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: ExpressiveSpacing.s4,
                  children: <Widget>[
                    if (trendGlyph != null)
                      ExpressiveIcon(
                        trendGlyph,
                        size: ExpressiveIconSize.small.dimension,
                        opticalSize: ExpressiveIconSize.small.dimension,
                        color: trendColor,
                      ),
                    if (signed != null)
                      Text(
                        signed,
                        style: theme.type.labelLarge.copyWith(
                          color: trendColor,
                        ),
                      ),
                    if (line != null)
                      Flexible(
                        child: expressiveTextChild(
                          line,
                          style: theme.type.bodyMedium.copyWith(
                            color: signed != null ? quiet : trendColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              if (series.length > 1)
                SizedBox(
                  width: 120,
                  child: ExpressiveSparkline(
                    points: <ExpressiveChartPoint>[
                      for (var i = 0; i < series.length; i++)
                        ExpressiveChartPoint(
                          RawWidgetsLocalizations.of(context)
                              .formatDecimal(i + 1),
                          series[i],
                        ),
                    ],
                    color: signed != null ? trendColor : colors.primary,
                  ),
                ),
              if (foot != null)
                Text(foot, style: theme.type.bodySmall.copyWith(color: quiet)),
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(
        ObjectFlagProperty<String Function(num value)?>.has('format', format),
      )
      ..add(IntProperty('fractionDigits', fractionDigits, defaultValue: 0))
      ..add(
        DiagnosticsProperty<Widget>(
          'supporting',
          supporting,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<ExpressiveTrend>('trend', trend, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveStatSize>(
          'size',
          size,
          defaultValue: ExpressiveStatSize.medium,
        ),
      )
      ..add(FlagProperty('emphasized', value: emphasized, ifTrue: 'emphasized'))
      ..add(
        DiagnosticsProperty<CrossAxisAlignment>(
          'crossAxisAlignment',
          crossAxisAlignment,
          defaultValue: CrossAxisAlignment.start,
        ),
      )
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(
        FlagProperty(
          'increaseIsPositive',
          value: increaseIsPositive,
          ifFalse: 'increase is bad news',
        ),
      )
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The size of an [ExpressiveAmount].
enum ExpressiveAmountSize {
  /// For a row or a sentence.
  inline,

  /// For a price or the title of a card.
  title,

  /// For the most important amount of a page.
  display,
}

/// An amount of money. Give it the text already written for its currency, such
/// as `$1,299.00`.
///
/// With [was] the old price is after it, struck through.
///
/// ```dart
/// ExpressiveAmount(r'$1,299.00', size: ExpressiveAmountSize.display, was: r'$1,499.00')
/// ```
class ExpressiveAmount extends StatelessWidget {
  /// The amount [text].
  const ExpressiveAmount(
    this.text, {
    this.size = ExpressiveAmountSize.inline,
    this.color,
    this.was,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Its style. The theme has none for it.
  ///
  /// Uses only `foregroundColor` and `textStyle`.
  final ExpressiveComponentThemeData? style;

  /// The amount as text, such as `$1,299.00` or `12,50 kr`.
  final String text;

  /// Its size.
  final ExpressiveAmountSize size;

  /// The colour; the theme's when null.
  final Color? color;

  /// The old price, struck through; null for none.
  final String? was;

  /// What a screen reader reads; when null, the amount and the old price.
  final String? semanticLabel;

  static final RegExp _decimals = RegExp(r'^(.*\d)([.,]\d{1,2})(\D*)$');

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final own = ExpressivePartStyle(
      const ExpressiveComponentThemeData(),
      style,
    );
    final ink = color ?? own.foreground ?? t.colors.onSurface;
    const figures = <FontFeature>[FontFeature.tabularFigures()];
    final (wholeKey, decimalKey) = switch (size) {
      ExpressiveAmountSize.inline => (
        ExpressiveTypeKey.bodyLarge,
        ExpressiveTypeKey.bodyLarge,
      ),
      ExpressiveAmountSize.title => (
        ExpressiveTypeKey.titleLarge,
        ExpressiveTypeKey.titleSmall,
      ),
      ExpressiveAmountSize.display => (
        ExpressiveTypeKey.displaySmall,
        ExpressiveTypeKey.headlineSmall,
      ),
    };
    final whole = t.type
        .of(wholeKey)
        .merge(own.textStyle)
        .copyWith(color: ink, fontFeatures: figures);
    final quiet = size != ExpressiveAmountSize.inline;
    final decimals = quiet
        ? t.type
              .of(decimalKey)
              .merge(own.textStyle)
              .copyWith(
                color: color ?? own.foreground ?? t.colors.onSurfaceVariant,
                fontFeatures: figures,
              )
        : whole;
    final match = _decimals.firstMatch(text);
    final was = this.was;
    return Semantics(
      container: true,
      label:
          semanticLabel ??
          (was == null
              ? text
              : ExpressiveLocalizations.of(context).amountWas(text, was)),
      child: ExcludeSemantics(
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: ExpressiveSpacing.s8,
          children: <Widget>[
            Text.rich(
              TextSpan(
                children: match == null
                    ? <TextSpan>[TextSpan(text: text, style: whole)]
                    : <TextSpan>[
                        TextSpan(text: match.group(1), style: whole),
                        TextSpan(text: match.group(2), style: decimals),
                        if (match.group(3)!.isNotEmpty)
                          TextSpan(text: match.group(3), style: decimals),
                      ],
              ),
              maxLines: 1,
              softWrap: false,
            ),
            if (was != null)
              Text(
                was,
                maxLines: 1,
                softWrap: false,
                style: t.type.bodyMedium.copyWith(
                  color: t.colors.onSurfaceVariant,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: t.colors.onSurfaceVariant,
                  fontFeatures: figures,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('text', Text(text)))
      ..add(
        EnumProperty<ExpressiveAmountSize>(
          'size',
          size,
          defaultValue: ExpressiveAmountSize.inline,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(StringProperty('was', was, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Rating
// ---------------------------------------------------------------------------

/// The size of the stars.
enum ExpressiveRatingSize {
  /// 20.
  small(ExpressiveIconSize.small),

  /// 24.
  medium(ExpressiveIconSize.medium),

  /// 32.
  large(ExpressiveIconSize.large);

  const ExpressiveRatingSize(this.icon);

  /// The size of a star.
  final ExpressiveIconSize icon;
}

/// A rating with stars, to choose or only to show.
///
/// A user chooses whole stars; a rating that is only shown can have half stars.
///
/// ```dart
/// ExpressiveRating(value: 4.5, size: ExpressiveRatingSize.small)
/// ```
class ExpressiveRating extends StatelessWidget {
  /// A rating of [value] stars.
  const ExpressiveRating({
    required this.value,
    this.max = 5,
    this.onChanged,
    this.size = ExpressiveRatingSize.medium,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(max > 0),
       assert(value >= 0 && value <= max);

  /// The style of each star, over [ExpressiveThemeData.ratingTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The number of stars, rounded to halves.
  final double value;

  /// The number of stars.
  final int max;

  /// Called with the number of the star that is pressed; null only shows the
  /// rating.
  final ValueChanged<int>? onChanged;

  /// Whether it can be changed.
  bool get enabled => onChanged != null;

  /// The size of the stars.
  final ExpressiveRatingSize size;

  /// The name for a screen reader.
  final String? semanticLabel;

  static String _number(BuildContext context, double value) =>
      RawWidgetsLocalizations.of(context)
          .formatDecimal((value * 10).roundToDouble() / 10);

  @override
  Widget build(BuildContext context) {
    final colors = context.expressiveTheme.colors;
    final halves = (value * 2).round();
    final change = onChanged;
    // Without onChanged it is a picture of a rating, read-only, not a
    // disabled control: its stars keep their colours.
    final row = Wrap(
      children: <Widget>[
        for (var i = 1; i <= max; i++)
          _star(
            context,
            index: i,
            filled: halves >= i * 2,
            half: halves == i * 2 - 1,
            on: colors.primary,
            off: colors.onSurfaceVariant,
            control: change != null,
            onPressed: change == null ? null : () => change(i),
          ),
      ],
    );
    if (change != null) {
      // The rating's node is as wide as its stars, where they stand: in a
      // column that stretches its children it spanned the column, a control
      // as wide as the page with its stars at one end.
      return Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: semanticLabel,
          value: ExpressiveLocalizations.of(context)
              .rated(_number(context, value), max),
          child: row,
        ),
      );
    }
    return Semantics(
      image: true,
      label:
          semanticLabel ??
          ExpressiveLocalizations.of(context)
              .rated(_number(context, value), max),
      child: ExcludeSemantics(child: row),
    );
  }

  Widget _star(
    BuildContext context, {
    required int index,
    required bool filled,
    required bool half,
    required Color on,
    required Color off,
    required bool control,
    required VoidCallback? onPressed,
  }) {
    final lit = filled || half;
    final t = context.expressiveTheme;
    final visual = t.ratingTheme.layeredUnder(style);
    final states = <WidgetState>{if (lit) WidgetState.selected};
    Widget glyph(BuildContext context) => ExpressiveIcon(
      half ? ExpressiveSymbols.starHalf : ExpressiveSymbols.star,
      selected: lit,
      color:
          visual.foregroundColor?.resolve(
            ExpressiveStyleScope.maybeOf(context)?.states ?? states,
          ) ??
          (lit ? on : off),
    );
    if (!control) {
      return ExpressiveSurface(
        componentStyle: visual,
        states: states,
        shape: t.shapes.none,
        color: expressiveTransparent,
        padding: EdgeInsets.zero,
        child: IconTheme.merge(
          data: IconThemeData(
            size: visual.iconSize?.resolve(states) ?? size.icon.dimension,
          ),
          child: Builder(builder: glyph),
        ),
      );
    }
    return ExpressivePressable(
      style: style,
      componentStyle: t.ratingTheme,
      shapes: ExpressivePressShapes.all(
        context.expressiveTheme.shapes.corner(ExpressiveCorner.full),
      ),
      motion: ExpressiveMotionKey.fastSpatial,
      color: on.withValues(alpha: 0),
      contentColor: on,
      bounded: false,
      // The 40dp state layer of an icon control, not Flutter's default
      // splash radius.
      rippleRadius: ExpressiveSpacing.s40 / 2,
      role: ExpressivePressRole.radio,
      selected: index == value,
      semanticLabel: ExpressiveLocalizations.of(context).rate(index, max),
      onPressed: onPressed,
      child: ExpressiveStyledContent(
        iconSize: size.icon.dimension,
        minimumSize: const Size.square(ExpressiveSpacing.s48),
        child: Builder(builder: glyph),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('max', max, defaultValue: 5))
      ..add(ObjectFlagProperty<ValueChanged<int>?>.has('onChanged', onChanged))
      ..add(
        EnumProperty<ExpressiveRatingSize>(
          'size',
          size,
          defaultValue: ExpressiveRatingSize.medium,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Message bubble
// ---------------------------------------------------------------------------

/// Who sent a message.
enum ExpressiveMessageSide {
  /// Another person. It is at the start.
  incoming,

  /// The user. It is at the end.
  outgoing,
}

/// The place of a message among several in a row from one person.
enum ExpressiveMessagePosition {
  /// The only one.
  single,

  /// The first.
  first,

  /// One between the first and the last.
  middle,

  /// The last.
  last,
}

/// Whether the user's own message was sent, read or failed.
enum ExpressiveMessageStatus {
  /// It is being sent.
  sending,

  /// It was sent.
  sent,

  /// It was read.
  read,

  /// It could not be sent.
  failed,
}

/// A message in a chat: the user's own at the end, another person's at the
/// start.
///
/// Several in a row from one person look like one block when [position] is set.
/// The first shows its [author], and the last its time and [status].
///
/// ```dart
/// ExpressiveMessageBubble(text: Text('See you at the trailhead'), side: ExpressiveMessageSide.outgoing, timestamp: Text('9:41'), status: ExpressiveMessageStatus.read)
/// ```
class ExpressiveMessageBubble extends StatelessWidget {
  /// A message that says [text].
  const ExpressiveMessageBubble({
    required this.text,
    required this.side,
    this.position = ExpressiveMessagePosition.single,
    this.author,
    this.timestamp,
    this.status,
    this.semanticText,
    this.time,
    this.onRetry,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.messageBubbleTheme].
  final ExpressiveComponentThemeData? style;

  /// The message.
  final Widget text;

  /// Who sent it.
  final ExpressiveMessageSide side;

  /// Its place among several in a row from one person.
  final ExpressiveMessagePosition position;

  /// The name of the person who sent it, above the first of several in a row.
  final Widget? author;

  /// When it was sent, below the last of several in a row.
  final Widget? timestamp;

  /// Whether the user's own message was sent or read, below the last of several
  /// in a row.
  final ExpressiveMessageStatus? status;

  /// The message for a screen reader, when [text] isn't a `Text`.
  final String? semanticText;

  /// When it was sent. It is written in the user's language, when there is no
  /// [timestamp].
  final DateTime? time;

  /// Called by a button that sends a failed message again; null shows no
  /// button.
  final VoidCallback? onRetry;

  bool get _outgoing => side == ExpressiveMessageSide.outgoing;

  bool get _closesRun =>
      position == ExpressiveMessagePosition.single ||
      position == ExpressiveMessagePosition.last;

  bool get _opensRun =>
      position == ExpressiveMessagePosition.single ||
      position == ExpressiveMessagePosition.first;

  /// The shape of the message.
  ExpressiveCornerBorder shapeIn(ExpressiveShapes shapes) {
    final step = shapes.corner(ExpressiveCorner.largeIncreased);
    final round = step.topStart;
    final tight = shapes.corner(ExpressiveCorner.extraSmall).topStart;
    final tightTop =
        position == ExpressiveMessagePosition.middle ||
        position == ExpressiveMessagePosition.last;
    final tightBottom =
        position == ExpressiveMessagePosition.middle ||
        position == ExpressiveMessagePosition.first;
    return ExpressiveCornerBorder(
      topStart: !_outgoing && tightTop ? tight : round,
      bottomStart: !_outgoing && tightBottom ? tight : round,
      topEnd: _outgoing && tightTop ? tight : round,
      bottomEnd: _outgoing && tightBottom ? tight : round,
      style: step.style,
      keepsBody: step.keepsBody,
    );
  }

  String _statusText(ExpressiveLocalizations strings) => switch (status) {
    ExpressiveMessageStatus.sending => strings.messageSending,
    ExpressiveMessageStatus.sent => strings.messageSent,
    ExpressiveMessageStatus.read => strings.messageRead,
    ExpressiveMessageStatus.failed => strings.messageFailed,
    null => '',
  };

  @override
  Widget build(BuildContext context) {
    // Its own sentence, when the app gives the message as a widget alone: the
    // time and the status in Expressive's words.
    final strings = ExpressiveLocalizations.of(context);
    final state = _outgoing ? status : null;
    final words = semanticText;
    final spoken = words != null
        ? null
        : <String>[
            if (_outgoing)
              strings.messageFromYou
            else
              ?expressiveChildText(author),
            ?expressiveChildText(text),
            ?(expressiveChildText(timestamp) ?? _timeLabel(context)),
            if (state != null) _statusText(strings),
          ].join(', ');
    return RawChatMessage(
      side: _outgoing ? RawChatSide.outgoing : RawChatSide.incoming,
      text: words ?? expressiveChildText(text) ?? '',
      semanticLabel: spoken,
      position: switch (position) {
        ExpressiveMessagePosition.single => RawChatRunPosition.single,
        ExpressiveMessagePosition.first => RawChatRunPosition.first,
        ExpressiveMessagePosition.middle => RawChatRunPosition.middle,
        ExpressiveMessagePosition.last => RawChatRunPosition.last,
      },
      sender: expressiveChildText(author),
      time: time,
      status: switch (status) {
        ExpressiveMessageStatus.sending => RawChatStatus.sending,
        ExpressiveMessageStatus.sent => RawChatStatus.sent,
        ExpressiveMessageStatus.read => RawChatStatus.read,
        ExpressiveMessageStatus.failed => RawChatStatus.failed,
        null => null,
      },
      onRetry: onRetry,
      builder: (context, d) => _drawn(context, d.timeLabel, d.retry),
    );
  }

  /// The [time] as text.
  String? _timeLabel(BuildContext context) {
    final at = time;
    if (at == null) return null;
    return RawWidgetsLocalizations.of(context).formatTimeOfDay(
      RawTimeOfDay.fromDateTime(at.toLocal()),
      alwaysUse24HourFormat:
          MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false,
    );
  }

  Widget _drawn(BuildContext context, String? timeLabel, VoidCallback? retry) {
    final theme = context.expressiveTheme;
    final strings = ExpressiveLocalizations.of(context);
    final colors = theme.colors;
    final container = _outgoing ? colors.primary : colors.surfaceContainerHigh;
    final ink = _outgoing ? colors.onPrimary : colors.onSurface;
    final quiet = colors.onSurfaceVariant;
    final name = author;
    final Widget? time =
        timestamp ?? (timeLabel == null ? null : Text(timeLabel));
    final state = _outgoing ? status : null;
    final showMeta = _closesRun && (time != null || state != null);
    final failed = state == ExpressiveMessageStatus.failed;
    final metaColor = failed ? colors.error : quiet;
    final statusGlyph = switch (state) {
      ExpressiveMessageStatus.sending => ExpressiveSymbols.schedule,
      ExpressiveMessageStatus.sent => ExpressiveSymbols.check,
      ExpressiveMessageStatus.read => ExpressiveSymbols.checkCircle,
      ExpressiveMessageStatus.failed => ExpressiveSymbols.error,
      null => null,
    };
    final metaStyle = theme.type.labelSmall.copyWith(color: metaColor);

    final states = <WidgetState>{if (failed) WidgetState.error};
    final resolved = theme.messageBubbleTheme.layeredUnder(style);
    final bubble = ExpressiveSurface(
      style: style,
      componentStyle: theme.messageBubbleTheme,
      states: states,
      color: container,
      contentColor: ink,
      shape: shapeIn(theme.shapes),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: ExpressiveSpacing.s16,
        vertical: ExpressiveSpacing.s10,
      ),
      child: expressiveTextChild(
        text,
        style: theme.type.bodyLarge
            .merge(resolved.textStyle?.resolve(states))
            .copyWith(color: resolved.foregroundColor?.resolve(states) ?? ink),
      ),
    );

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: _outgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: <Widget>[
        if (name != null && !_outgoing && _opensRun)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: ExpressiveSpacing.s16,
              bottom: ExpressiveSpacing.s4,
            ),
            child: expressiveTextChild(
              name,
              style: theme.type.labelMedium.copyWith(color: quiet),
            ),
          ),
        bubble,
        if (showMeta)
          Padding(
            // On the bubble's edge, under its start (its end for one sent): set
            // in, it lined up with neither the bubble nor the sender's name.
            padding: const EdgeInsets.only(top: ExpressiveSpacing.s4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: ExpressiveSpacing.s4,
              children: <Widget>[
                if (time != null)
                  Flexible(child: expressiveTextChild(time, style: metaStyle)),
                if (statusGlyph != null)
                  ExpressiveIcon(
                    statusGlyph,
                    selected: state == ExpressiveMessageStatus.read,
                    size: ExpressiveIconSize.small.dimension,
                    opticalSize: ExpressiveIconSize.small.dimension,
                    color: state == ExpressiveMessageStatus.read
                        ? colors.primary
                        : metaColor,
                  ),
                if (failed)
                  Flexible(child: Text(_statusText(strings), style: metaStyle)),
              ],
            ),
          ),
        if (retry != null)
          ExpressiveTextButton(
            onPressed: retry,
            icon: const Icon(ExpressiveSymbols.refresh),
            child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
          ),
      ],
    );

    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: _closesRun ? ExpressiveSpacing.s12 : ExpressiveSpacing.s2,
      ),
      child: Row(
        children: <Widget>[
          if (_outgoing) const Spacer(),
          Flexible(
            flex: 4,
            child: Align(
              alignment: _outgoing
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: column,
            ),
          ),
          if (!_outgoing) const Spacer(),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('text', text))
      ..add(EnumProperty<ExpressiveMessageSide>('side', side))
      ..add(
        EnumProperty<ExpressiveMessagePosition>(
          'position',
          position,
          defaultValue: ExpressiveMessagePosition.single,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('author', author, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('timestamp', timestamp, defaultValue: null),
      )
      ..add(
        EnumProperty<ExpressiveMessageStatus>(
          'status',
          status,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticText', semanticText, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('time', time, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry));
  }
}
