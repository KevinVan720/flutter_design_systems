import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawCounter, RawMotion, RawStat, RawWidgetsLocalizations;

import '../../chrome_metrics.dart';
import '../../parts/amount_words.dart';
import '../../theme.dart';
import '../../parts/glide.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// The sizes of a [FrostedMoney]. The dollar sign and the cents are smaller and
/// higher than the number.
enum FrostedMoneySize {
  /// 96, for the main number of a desktop. A phone shows it as [large].
  extraLarge(
    FrostedChromeMetrics.moneyGiant,
    FrostedChromeMetrics.moneyCentsGiant,
    FrostedChromeMetrics.moneyDropGiant,
    -0.035,
  ),

  /// 64, for the main number of a phone.
  large(
    FrostedChromeMetrics.moneyDisplay,
    FrostedChromeMetrics.moneyCentsDisplay,
    FrostedChromeMetrics.moneyDropDisplay,
    -0.035,
  ),

  /// 40, for a number in a card.
  regular(
    FrostedChromeMetrics.moneyFigure,
    FrostedChromeMetrics.moneyCentsFigure,
    FrostedChromeMetrics.moneyDropFigure,
    -0.03,
  ),

  /// 28, for a smaller number.
  small(
    FrostedChromeMetrics.moneyFigureSmall,
    FrostedChromeMetrics.moneyCentsFigureSmall,
    FrostedChromeMetrics.moneyDropFigureSmall,
    -0.025,
  );

  const FrostedMoneySize(this.size, this.cents, this.drop, this.tracking);

  /// The size of the number.
  final double size;

  /// The size of the dollar sign, the plus or minus, and the cents.
  final double cents;

  /// How far those are below the top, in ems.
  final double drop;

  /// The letter spacing of the number, in ems.
  final double tracking;
}

/// A large amount of money, with a smaller dollar sign and smaller cents.
///
/// Money that came in ([flow], or a positive amount with [sign]) is green.
/// [unsigned] leaves out the minus, and [cents] false the cents. With [fit] an
/// amount that is too wide becomes smaller. A screen reader reads it as one
/// amount.
///
/// ```dart
/// FrostedMoney(48210.66)
/// ```
///
/// ```dart
/// FrostedMoney(286.40, size: FrostedMoneySize.regular)
/// ```
class FrostedMoney extends StatelessWidget {
  /// An [amount] of money.
  const FrostedMoney(
    this.amount, {
    this.flow = FrostedMoneyFlow.balance,
    this.size = FrostedMoneySize.large,
    this.sign = false,
    this.cents = true,
    this.fit = true,
    this.color,
    this.unsigned = false,
    this.tabular = false,
    this.style,
    super.key,
  });

  /// The amount in dollars. A negative one is money that went out or is owed.
  final num amount;

  /// Which way the money moved. Money that came in is green.
  final FrostedMoneyFlow flow;

  /// Its size.
  final FrostedMoneySize size;

  /// Whether a positive amount has a plus and is green.
  final bool sign;

  /// Whether it has cents; false rounds to dollars.
  final bool cents;

  /// Whether it becomes smaller when it doesn't fit.
  final bool fit;

  /// The colour of the number; null uses that of the [flow].
  final Color? color;

  /// Whether a negative amount has no minus, as for a balance that is owed.
  final bool unsigned;

  /// Whether all digits have the same width, as for a number that changes.
  final bool tabular;

  /// Its style, over [FrostedComponentThemes.money], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.money],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    // The 96 is the desktop's; a phone has no room for it.
    final s =
        size == FrostedMoneySize.extraLarge &&
            !FrostedBreakpoints.isWide(context)
        ? FrostedMoneySize.large
        : size;
    final shown = unsigned ? amount.abs() : amount;
    final green = flow == FrostedMoneyFlow.inflow || (sign && shown > 0);
    final base = switch (s) {
      FrostedMoneySize.extraLarge => t.textTheme.displayLarge,
      FrostedMoneySize.large => t.textTheme.displayMedium,
      FrostedMoneySize.regular => t.textTheme.displaySmall,
      FrostedMoneySize.small => t.textTheme.headlineLarge,
    };
    var whole = base.tracked(s.tracking).c(color ?? t.flowColor(flow));
    if (green) whole = whole.c(color ?? t.colorScheme.moneyIn);
    if (tabular) whole = whole.tabular;
    // `.money .cur, .money .cts`: the cents size, on a line of their own
    // height, -.01em, in the quiet ink (the green itself for money in: the
    // source's 0.72 of it read 2.9:1).
    final quiet = base
        .at(s.cents)
        .copyWith(height: 1)
        .tracked(-0.01)
        .c(green ? t.colorScheme.moneyIn : t.colorScheme.textTertiary);
    Widget figure = _Stepped(
      amount: shown,
      sign: sign,
      cents: cents,
      size: s,
      whole: whole,
      quiet: quiet,
    );
    if (fit) {
      figure = FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: figure,
      );
    }
    return Semantics(
      label: frostedAmountText(context, shown, sign: sign, cents: cents),
      excludeSemantics: true,
      child: figure,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<num>('amount', amount))
      ..add(
        EnumProperty<FrostedMoneyFlow>(
          'flow',
          flow,
          defaultValue: FrostedMoneyFlow.balance,
        ),
      )
      ..add(
        EnumProperty<FrostedMoneySize>(
          'size',
          size,
          defaultValue: FrostedMoneySize.large,
        ),
      )
      ..add(FlagProperty('sign', value: sign, ifTrue: 'sign'))
      ..add(FlagProperty('cents', value: cents, ifFalse: 'cents: false'))
      ..add(FlagProperty('fit', value: fit, ifFalse: 'fit: false'))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(FlagProperty('unsigned', value: unsigned, ifTrue: 'unsigned'))
      ..add(FlagProperty('tabular', value: tabular, ifTrue: 'tabular'));
  }
}

/// The layout of the dollar sign, the number and the cents, with their tops on
/// one line.
class _Stepped extends StatelessWidget {
  const _Stepped({
    required this.amount,
    required this.sign,
    required this.cents,
    required this.size,
    required this.whole,
    required this.quiet,
  });

  final num amount;
  final bool sign;
  final bool cents;
  final FrostedMoneySize size;
  final TextStyle whole;
  final TextStyle quiet;

  @override
  Widget build(BuildContext context) {
    final parts = frostedAmountParts(context, amount, sign: sign, cents: cents);
    final small = size.cents;
    Widget part(String text, {required double before, required double after}) =>
        Padding(
          padding: EdgeInsetsDirectional.only(
            top: small * size.drop,
            start: before,
            end: after,
          ),
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            textScaler: TextScaler.noScaling,
            style: quiet,
          ),
        );
    // Figures read left to right in every language: the sign and the
    // currency stay in front, right to left too.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          part(
            '${parts.sign}\$',
            before: 0,
            after: small * FrostedChromeMetrics.moneyCurrencyGap,
          ),
          Text(
            parts.whole,
            maxLines: 1,
            softWrap: false,
            textScaler: TextScaler.noScaling,
            style: whole,
          ),
          if (cents)
            part(
              '${parts.decimal}${parts.cents}',
              before: small * FrostedChromeMetrics.moneyCentsGap,
              after: 0,
            ),
        ],
      ),
    );
  }
}

/// The sizes of a [FrostedAmount].
enum FrostedAmountSize {
  /// 12, in a paler colour, as for the total of a day.
  extraSmall,

  /// 14, as for an option of a menu.
  small,

  /// 16, for the end of a row.
  regular,

  /// 20, for a statistic.
  large,

  /// 28, for a statistic on a desktop.
  extraLarge,
}

/// An amount of money in a row or a column, with digits of one width and paler
/// cents.
///
/// With [signed] a positive amount has a plus and is green, and a negative one
/// has a minus. Without it the amount is a balance. A screen reader reads it as
/// one amount.
///
/// ```dart
/// FrostedAmount(-10.99)
/// ```
///
/// ```dart
/// FrostedAmount(6248.30, signed: false)
/// ```
class FrostedAmount extends StatelessWidget {
  /// An [amount] of money.
  const FrostedAmount(
    this.amount, {
    this.signed = true,
    this.size = FrostedAmountSize.regular,
    this.cents = true,
    this.color,
    this.textAlign,
    this.style,
    super.key,
  });

  /// The amount in dollars. A negative one is money that went out.
  final num amount;

  /// Whether it shows with a plus or a minus which way the money moved.
  final bool signed;

  /// Its size.
  final FrostedAmountSize size;

  /// Whether it has cents; false rounds to dollars.
  final bool cents;

  /// The colour of the dollars; null uses the text colour.
  final Color? color;

  /// The alignment; null is at the end.
  final TextAlign? textAlign;

  /// The text style, over that of its [size].
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    label: frostedAmountText(context, amount, sign: signed, cents: cents),
    excludeSemantics: true,
    child: Text.rich(
      _span(context),
      maxLines: 1,
      softWrap: false,
      textDirection: TextDirection.ltr,
      textAlign: _figureAlign(context, textAlign ?? TextAlign.end),
    ),
  );

  /// The width of the amount on one line at the text scale of [context].
  double _naturalWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style,
        children: [_span(context)],
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  TextSpan _span(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final parts = frostedAmountParts(
      context,
      amount,
      sign: signed,
      cents: cents,
    );
    final green = signed && amount > 0;
    final micro = size == FrostedAmountSize.extraSmall;
    final style = switch (size) {
      // `.amt { font: 500 16px/1.2 }`: a 19.2 line, and 16.8 where a row
      // sets it at 14 (`.part .amt`, `.fan-l .amt`); the theme's 20 and 16
      // stood every legend entry 0.8 taller (Home's October tile 2.4 by
      // its fourth row).
      FrostedAmountSize.regular =>
        t.textTheme.amount.tracked(-0.005).line(16 * 1.2),
      FrostedAmountSize.small =>
        t.textTheme.amountSmall.tracked(-0.005).line(14 * 1.2),
      // `.day .amt`: 500 12/1 in the text face.
      FrostedAmountSize.extraSmall =>
        t.textTheme.labelSmall.text.tabular.copyWith(height: 1),
      FrostedAmountSize.large => t.textTheme.stat.tracked(-0.02),
      // `.stat-v`, `.cell-amt { font: 500 20px/1.1 }`: the line a tenth
      // over the size at every size (30.8 at 28, 17.6 at 16), not the 20's
      // 22 carried to them (a desktop stat stood 8.8 short, its caption 4
      // high; a small pane's figure 2.2 low).
      FrostedAmountSize.extraLarge =>
        t.textTheme.stat.at(28).line(28 * 1.1).tracked(-0.025),
    }.merge(this.style);
    final main = green
        ? t.colorScheme.moneyIn
        : color ??
              (micro ? t.colorScheme.textSecondary : t.colorScheme.textPrimary);
    final centsInk = green
        ? t.colorScheme.moneyIn
        : size == FrostedAmountSize.extraSmall
        ? main
        : t.colorScheme.textTertiary;
    return TextSpan(
      style: style.c(main),
      children: [
        TextSpan(text: '${parts.sign}\$${parts.whole}'),
        if (cents)
          TextSpan(
            text: '${parts.decimal}${parts.cents}',
            style: TextStyle(color: centsInk),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('amount', amount))
      ..add(FlagProperty('signed', value: signed, ifFalse: 'signed: false'))
      ..add(
        EnumProperty<FrostedAmountSize>(
          'size',
          size,
          defaultValue: FrostedAmountSize.regular,
        ),
      )
      ..add(FlagProperty('cents', value: cents, ifFalse: 'cents: false'))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(EnumProperty<TextAlign>('textAlign', textAlign, defaultValue: null))
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null));
  }
}

/// A number in a line of text, in the typeface for numbers, with the size and
/// the colour of the line.
///
/// ```dart
/// FrostedNumberText('4,000')
/// ```
class FrostedNumberText extends StatelessWidget {
  /// A number as [text].
  const FrostedNumberText(this.text, {this.style, super.key});

  /// The number.
  final String text;

  /// The text style from which it takes its size and colour; null uses that of
  /// the line.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    var figures = base.display.medium.tabular;
    if (base.fontSize != null) figures = figures.tracked(-0.005);
    return Text(
      text,
      style: figures,
      textDirection: TextDirection.ltr,
      textAlign: _figureAlign(context, null),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null));
  }
}

/// The alignment of a number. Numbers are always written from left to right,
/// but their start and end are those of the page.
TextAlign? _figureAlign(BuildContext context, TextAlign? align) {
  final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
  return switch (align) {
    TextAlign.start || null => rtl ? TextAlign.right : align,
    TextAlign.end => rtl ? TextAlign.left : TextAlign.right,
    _ => align,
  };
}

/// The space before the percent sign.
const double _percentSignGap = 1;

/// The sizes of a [FrostedPercent].
enum FrostedPercentSize {
  /// 20, for a row.
  regular,

  /// 16, at least 40 wide and at the end, for a card.
  small,
}

/// A percentage, with a small percent sign.
///
/// ```dart
/// FrostedPercent(115)
/// ```
///
/// ```dart
/// FrostedPercent(71, size: FrostedPercentSize.small)
/// ```
class FrostedPercent extends StatelessWidget {
  /// A percentage of [percent].
  const FrostedPercent(
    this.percent, {
    this.size = FrostedPercentSize.regular,
    this.color,
    this.style,
    super.key,
  });

  /// The percentage.
  final int percent;

  /// Its size.
  final FrostedPercentSize size;

  /// The colour; null uses that of the size.
  final Color? color;

  /// Its style, over [FrostedComponentThemes.money], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.money],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final small = size == FrostedPercentSize.small;
    // The face's own figures, not the stat's tabular ones: `.pct`, `.goal-pct`
    // and `.gc-p` set no `font-variant-numeric` (a tabular 1 stood 71% 6
    // wider than the source's).
    final style =
        (small
                ? t.textTheme.stat.at(16).copyWith(height: 1).tracked(-0.01)
                : t.textTheme.stat.copyWith(height: 1).tracked(-0.02))
            .copyWith(fontFeatures: const []);
    final colour =
        color ??
        (small ? t.colorScheme.textPrimary : t.colorScheme.textSecondary);
    // The reader's digits, and their sign after them or before.
    final words = RawWidgetsLocalizations.of(context);
    final written = words.formatPercent(percent / 100);
    final digits = words.formatDecimal(percent);
    final at = written.indexOf(digits);
    final last = digits.length - 1;
    TextSpan sign(String text) => TextSpan(
      text: text,
      style: style
          .at(12)
          .c(t.colorScheme.textTertiary)
          .copyWith(letterSpacing: style.letterSpacing, height: 1),
    );
    Widget figure = Text.rich(
      TextSpan(
        style: style.c(colour),
        children: [
          if (at > 0) sign(written.substring(0, at)),
          if (last > 0) TextSpan(text: digits.substring(0, last)),
          // The room before the `%` as the last figure's own tracking: a
          // WidgetSpan's placeholder brings the face's own line into the
          // line on CanvasKit (23 for a 20 figure set at height 1).
          TextSpan(
            text: digits.substring(last),
            style: TextStyle(
              letterSpacing: (style.letterSpacing ?? 0) + _percentSignGap,
            ),
          ),
          // `small`: 12, in the quiet ink, 1 after the figure; on its own
          // 12 line (the unitless `line-height: 1` it inherits), not the
          // figure's, which would hang under the figure's and stand the
          // line 1 taller; the figure's tracking as it computed it.
          if (at >= 0) sign(written.substring(at + digits.length)),
        ],
      ),
      maxLines: 1,
      softWrap: false,
      textAlign: small ? TextAlign.end : null,
    );
    if (small) {
      figure = ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: FrostedChromeMetrics.goalCardShare,
        ),
        child: figure,
      );
    }
    return Semantics(label: written, excludeSemantics: true, child: figure);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('percent', percent))
      ..add(
        EnumProperty<FrostedPercentSize>(
          'size',
          size,
          defaultValue: FrostedPercentSize.regular,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

// The words of [words] when it is a plain [Text]; null for any other widget.
String? _plainWords(Widget? words) => switch (words) {
  Text(:final data?) => data,
  _ => null,
};

/// The layouts of [FrostedStats].
enum FrostedStatVariant {
  /// One below the other, each with the label at the start and the number at
  /// the end, and thin lines between them. On a desktop they are columns with
  /// large numbers.
  lines,

  /// Side by side, each with the label above the number.
  columns,

  /// Three side by side with thin lines between them. On a desktop they are
  /// below each other.
  cells,
}

/// A statistic: a [caption] with an [amount], or with any other number as
/// [value], and perhaps a [note]. Several belong in a [FrostedStats].
///
/// ```dart
/// FrostedFigure(3214.09, caption: Text('Spent'))
/// ```
///
/// ```dart
/// FrostedFigure(6825, caption: Text('In'), flow: FrostedMoneyFlow.inflow)
/// ```
class FrostedFigure extends StatelessWidget {
  /// A statistic with an [amount].
  const FrostedFigure(
    this.amount, {
    required this.caption,
    this.signed = false,
    this.cents = true,
    this.note,
    this.flow = FrostedMoneyFlow.balance,
    this.value,
    this.style,
    super.key,
  });

  /// The amount in dollars.
  final num amount;

  /// The label.
  final Widget caption;

  /// Whether it shows with a plus or a minus which way the money moved.
  final bool signed;

  /// Whether it has cents.
  final bool cents;

  /// The text below the number.
  final Widget? note;

  /// Which way the money moved. Money that came in is green.
  final FrostedMoneyFlow flow;

  /// Another number instead of the amount.
  final Widget? value;

  /// The number in [size].
  Widget figure(BuildContext context, {required FrostedAmountSize size}) =>
      value ?? _amountAt(context, size);

  /// Reads [drawn] as one statistic: the [caption], the number, and with
  /// [noted] the [note]. When one of them isn't plain text they are read one
  /// after the other.
  Widget _read(BuildContext context, Widget drawn, {bool noted = true}) {
    final name = _plainWords(caption);
    final heard = switch (value) {
      null => frostedAmountText(
        context,
        amount,
        sign: signed || flow == FrostedMoneyFlow.inflow,
        cents: cents,
      ),
      FrostedPercent(:final percent) => RawWidgetsLocalizations.of(
        context,
      ).formatPercent(percent / 100),
      final other => _plainWords(other),
    };
    final footnote = noted ? _plainWords(note) : null;
    if (name == null ||
        heard == null ||
        (noted && note != null && footnote == null)) {
      return Semantics(container: true, child: drawn);
    }
    return RawStat(
      label: name,
      value: heard,
      footnote: footnote,
      builder: (_, _) => drawn,
    );
  }

  FrostedAmount _amountAt(BuildContext context, FrostedAmountSize size) =>
      FrostedAmount(
        amount,
        signed: signed || flow == FrostedMoneyFlow.inflow,
        cents: cents,
        size: size,
        color: flow == FrostedMoneyFlow.transfer
            ? FrostedTheme.pageOf(context).colorScheme.textSecondary
            : null,
        textAlign: TextAlign.start,
      );

  /// Its style, over [FrostedComponentThemes.money], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.money],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    return _read(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FrostedChromeMetrics.figureLineGap,
        children: [
          frostedText(context, caption, t.textTheme.labelMedium),
          figure(context, size: FrostedAmountSize.large),
          if (note != null)
            frostedText(context, note!, t.textTheme.labelMedium),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<num>('amount', amount))
      ..add(DiagnosticsProperty<Widget>('caption', caption))
      ..add(FlagProperty('signed', value: signed, ifTrue: 'signed'))
      ..add(FlagProperty('cents', value: cents, ifFalse: 'cents: false'))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(
        EnumProperty<FrostedMoneyFlow>(
          'flow',
          flow,
          defaultValue: FrostedMoneyFlow.balance,
        ),
      );
  }
}

/// Statistics in a card or on a page, in one of three layouts.
///
/// ```dart
/// FrostedStats(children: [FrostedFigure(3214.09, caption: Text('Spent')), FrostedFigure(285.91, caption: Text('Left'))])
/// ```
class FrostedStats extends StatelessWidget {
  /// A group of [FrostedFigure]s.
  const FrostedStats({
    required this.children,
    this.variant = FrostedStatVariant.lines,
    this.style,
    super.key,
  });

  /// The statistics.
  final List<FrostedFigure> children;

  /// The layout.
  final FrostedStatVariant variant;

  /// Its style, over [FrostedComponentThemes.money], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.money],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final wide = FrostedBreakpoints.isWide(context);
    final hairline = BorderSide(color: t.colorScheme.border);
    switch (variant) {
      case FrostedStatVariant.lines when !wide:
        // `.stats { border-top }` and `.stat + .stat { border-top }`: a
        // hairline over every line. `.stat { flex-direction: row-reverse;
        // justify-content: space-between; padding: 10px 0 }`: the figure,
        // first in the markup, is drawn at the far end and its caption at
        // the start ("Left to spend · 3 days to go" ... "$213.88"), 10 over
        // and under.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final f in children)
              Container(
                decoration: BoxDecoration(border: Border(top: hairline)),
                padding: const EdgeInsets.symmetric(
                  vertical: FrostedChromeMetrics.statInset,
                ),
                child: f._read(
                  context,
                  Row(
                    spacing: FrostedChromeMetrics.statGap,
                    children: [
                      Expanded(
                        child: frostedText(
                          context,
                          f.caption,
                          t.textTheme.bodyMedium,
                        ),
                      ),
                      f.figure(context, size: FrostedAmountSize.large),
                    ],
                  ),
                  noted: false,
                ),
              ),
          ],
        );
      case FrostedStatVariant.lines:
        // The desktop: a row of columns, each figure at 28 over its caption
        // (12, the caption ink), as `.stat { flex-direction: column }` keeps
        // the markup's order (the `.stat-v` first); 24 between them with a
        // hairline. Nothing under them: the 4 under the spending hero's is
        // that hero's (`.spent .stats { padding: 0 0 4px }`), not a
        // category's or a record's (`.stats--cat`), which it stood 4 tall.
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, f) in children.indexed)
              Container(
                margin: EdgeInsetsDirectional.only(
                  start: i == 0 ? 0 : FrostedChromeMetrics.statGapWide,
                ),
                // `.stat + .stat`: 24 of margin, a 1 hairline (an inset
                // shadow, so it takes none of the 24 of padding).
                padding: EdgeInsetsDirectional.only(
                  start: i == 0
                      ? 0
                      : FrostedChromeMetrics.statGapWide -
                            FrostedChromeMetrics.outline,
                ),
                decoration: BoxDecoration(
                  border: i == 0 ? null : BorderDirectional(start: hairline),
                ),
                child: f._read(
                  context,
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: FrostedChromeMetrics.statLineGapWide,
                    children: [
                      f.figure(context, size: FrostedAmountSize.extraLarge),
                      frostedText(context, f.caption, t.textTheme.labelMedium),
                    ],
                  ),
                  noted: false,
                ),
              ),
          ],
        );
      case FrostedStatVariant.columns:
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: FrostedChromeMetrics.figuresGap,
          children: [for (final f in children) f],
        );
      case FrostedStatVariant.cells when !wide:
        // `.cfigs`: .8, 1.2 and 1 of the width (the middle cell holds the
        // longest figure), the second and third 12 past a hairline 12 in.
        const shares = [8, 12, 10];
        int share(int i) => shares[i % shares.length];
        return LayoutBuilder(
          builder: (context, box) {
            // One scale for every figure: the cell that runs out of room
            // first sets it for all (fitted each to its own cell, large text
            // stood the three at three sizes). A figure given as [value]
            // fits its own cell alone.
            final total = [for (var i = 0; i < children.length; i++) share(i)]
                .fold(0, (a, b) => a + b);
            final inset =
                2 * FrostedChromeMetrics.cardFigureGap -
                FrostedChromeMetrics.outline +
                hairline.width;
            final amounts = [
              for (final f in children)
                f.value == null
                    ? f._amountAt(context, FrostedAmountSize.large)
                    : null,
            ];
            final naturals = [
              for (final a in amounts) a?._naturalWidth(context),
            ];
            var scale = 1.0;
            for (final (i, natural) in naturals.indexed) {
              if (natural == null || natural <= 0) continue;
              final room =
                  box.maxWidth * share(i) / total - (i == 0 ? 0 : inset);
              if (room < natural * scale) {
                scale = room.clamp(0, natural) / natural;
              }
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, f) in children.indexed)
                  Expanded(
                    flex: share(i),
                    child: Container(
                      margin: EdgeInsetsDirectional.only(
                        start: i == 0 ? 0 : FrostedChromeMetrics.cardFigureGap,
                      ),
                      // `.cfig + .cfig`: 12 of margin, an inset hairline and
                      // 12 of padding (the hairline takes none of it).
                      padding: EdgeInsetsDirectional.only(
                        start: i == 0
                            ? 0
                            : FrostedChromeMetrics.cardFigureGap -
                                  FrostedChromeMetrics.outline,
                      ),
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : BorderDirectional(start: hairline),
                      ),
                      child: f._read(
                        context,
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: FrostedChromeMetrics.cardFigureLineGap,
                          children: [
                            frostedText(
                              context,
                              f.caption,
                              t.textTheme.labelMedium,
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: amounts[i] == null || scale >= 1
                                  ? f.figure(
                                      context,
                                      size: FrostedAmountSize.large,
                                    )
                                  : SizedBox(
                                      width: naturals[i]! * scale,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: amounts[i],
                                      ),
                                    ),
                            ),
                            if (f.note != null)
                              frostedText(
                                context,
                                f.note!,
                                t.textTheme.labelMedium,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      case FrostedStatVariant.cells:
        // The desktop: label beside figure (its note under the figure, at
        // the end), 10 over and under, hairlines between.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, f) in children.indexed)
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: FrostedChromeMetrics.cardFigureInsetWide,
                ),
                decoration: BoxDecoration(
                  border: i == 0 ? null : Border(top: hairline),
                ),
                child: f._read(
                  context,
                  Row(
                    spacing: FrostedChromeMetrics.cardFigureGap,
                    children: [
                      Expanded(
                        child: frostedText(
                          context,
                          f.caption,
                          t.textTheme.bodyMedium,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: FrostedChromeMetrics.cardFigureLineGap,
                        children: [
                          f.figure(context, size: FrostedAmountSize.large),
                          if (f.note != null)
                            frostedText(
                              context,
                              f.note!,
                              t.textTheme.labelMedium,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedFigure>('children', children))
      ..add(
        EnumProperty<FrostedStatVariant>(
          'variant',
          variant,
          defaultValue: FrostedStatVariant.lines,
        ),
      );
  }
}

/// An amount of money that counts to its new value when it changes. A screen
/// reader reads only the new value. Under Reduce Motion it changes at once.
///
/// [FrostedCounter.number] is for any other number, as seconds or points. Only
/// the digits that change move, up when the number grows and down when it
/// falls.
///
/// ```dart
/// FrostedCounter(balance, size: FrostedMoneySize.regular)
/// ```
class FrostedCounter extends StatelessWidget {
  /// An [amount] of money that counts to a new value.
  const FrostedCounter(
    this.amount, {
    this.flow = FrostedMoneyFlow.balance,
    this.size = FrostedMoneySize.large,
    this.sign = false,
    this.duration,
    this.style,
    super.key,
  }) : format = null,
       textStyle = null,
       _isMoney = true;

  /// A plain number, written by [format]; null uses the digits of the reader's
  /// language. The [textStyle] is over the [DefaultTextStyle]. Its [style] uses
  /// only `motion`.
  const FrostedCounter.number(
    this.amount, {
    this.format,
    this.textStyle,
    this.duration,
    this.style,
    super.key,
  }) : flow = FrostedMoneyFlow.balance,
       size = FrostedMoneySize.large,
       sign = false,
       _isMoney = false;

  final bool _isMoney;

  /// Writes a plain number, as with a unit.
  final String Function(num value)? format;

  /// The text style of a plain number.
  final TextStyle? textStyle;

  /// The number.
  final num amount;

  /// Which way the money moved.
  final FrostedMoneyFlow flow;

  /// The size.
  final FrostedMoneySize size;

  /// Whether a positive amount has a plus.
  final bool sign;

  /// How long it takes to count; null uses the theme's slow duration.
  final Duration? duration;

  /// Its style, over [FrostedComponentThemes.money], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => _isMoney
      ? FrostedStyled(
          layers: [style, FrostedTheme.of(context).components.money],
          child: _buildPart(context),
        )
      : _buildNumber(context);

  Widget _buildNumber(BuildContext context) {
    final motion = context.frostedTheme.motion;
    final size =
        textStyle?.fontSize ?? DefaultTextStyle.of(context).style.fontSize;
    final rise =
        MediaQuery.textScalerOf(context).scale(size ?? FrostedSpacing.s16) *
        .75;
    return RawCounter(
      value: amount,
      format: format,
      style: textStyle,
      motion:
          style?.motion ??
          RawMotion.timed(
            duration: duration ?? motion.slow,
            curve: motion.curve,
            // The old figure is as far gone as the new one is here.
            reverseCurve: motion.curve.flipped,
          ),
      transitionBuilder: (context, details, isUp, child) => FrostedGlide(
        presence: details.presence,
        rise: details.isAhead == isUp ? rise : -rise,
        child: child,
      ),
    );
  }

  Widget _buildPart(BuildContext context) => Semantics(
    label: frostedAmountText(context, amount, sign: sign),
    excludeSemantics: true,
    child: TweenAnimationBuilder<double>(
      tween: Tween<double>(end: amount.toDouble()),
      duration: FrostedMotion.of(context).moves
          ? duration ?? FrostedMotion.of(context).slow
          : Duration.zero,
      curve: FrostedMotion.of(context).curve,
      builder: (context, rolled, _) => FrostedMoney(
        rolled,
        flow: flow,
        size: size,
        sign: sign,
        tabular: true,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        ObjectFlagProperty<String Function(num value)?>.has('format', format),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<num>('amount', amount))
      ..add(
        EnumProperty<FrostedMoneyFlow>(
          'flow',
          flow,
          defaultValue: FrostedMoneyFlow.balance,
        ),
      )
      ..add(
        EnumProperty<FrostedMoneySize>(
          'size',
          size,
          defaultValue: FrostedMoneySize.large,
        ),
      )
      ..add(FlagProperty('sign', value: sign, ifTrue: 'sign'))
      ..add(
        DiagnosticsProperty<Duration>('duration', duration, defaultValue: null),
      );
  }
}
