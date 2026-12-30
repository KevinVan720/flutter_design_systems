import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/relief.dart';
import '../../icons.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../theme.dart';
import '../badge/badge.dart';
import '../charts/charts.dart';
import '../pressable/pressable.dart';
import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// The size of a [Fluent2Stat]'s number.
enum Fluent2StatSize {
  /// 32, for several side by side; the default.
  medium,

  /// 40, for the most important number of a page.
  large,
}

/// How a number has changed.
///
/// ```dart
/// Fluent2StatDelta('-3 h vs last week', up: false, good: true)
/// ```
@immutable
class Fluent2StatDelta {
  /// A change with [text], such as "+12% vs last week".
  const Fluent2StatDelta(this.text, {this.child, this.up = true, this.good});

  /// The text.
  final String text;

  /// Shown instead of [text], which still names it for a screen reader.
  final Widget? child;

  /// Whether the number went up; false for down.
  final bool up;

  /// Whether the change is good, which makes it green instead of red. When null, up is good.
  final bool? good;

  /// Whether it is shown as good.
  bool get isGood => good ?? up;
}

/// A number with a label, as on a dashboard. It can also show its change and a small chart.
///
/// Put several in a [RawStatGroup], so that their numbers have the same size.
///
/// ```dart
/// Fluent2Stat(label: Text('Files shared'), value: Text('1,284'), delta: Fluent2StatDelta('+12% vs last week'), caption: Text('Across 6 channels'))
/// ```
class Fluent2Stat extends StatelessWidget {
  /// A card with [label] and [value].
  const Fluent2Stat({
    required this.label,
    required this.value,
    this.unit,
    this.delta,
    this.caption,
    this.icon,
    this.trend,
    this.size = Fluent2StatSize.medium,
    this.framed = true,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// What the number is.
  final Widget label;

  /// The number as text, such as "1,284".
  final Widget value;

  /// The unit after the number, such as "GB".
  final Widget? unit;

  /// How the number has changed.
  final Fluent2StatDelta? delta;

  /// A small text under the number.
  final Widget? caption;

  /// An icon before the label.
  final Widget? icon;

  /// The last values, for a small chart. It needs at least two.
  final List<double>? trend;

  /// The size of the number.
  final Fluent2StatSize size;

  /// Whether it is on a card.
  final bool framed;

  /// Called when the card is pressed; null makes it a plain card. Not used when [framed] is false.
  final VoidCallback? onPressed;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Its style, over [Fluent2ComponentThemes.stat], around the whole component; see [Fluent2Styled].
  ///
  /// Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.stat],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final d = delta;
    final figure = (size == Fluent2StatSize.large ? t.largeTitle : t.title1)
        .figuresIn(t)
        .c(t.textPrimary);
    final head = Row(
      spacing: t.spacing.sNudge,
      children: [
        if (icon != null) fluent2IconSlot(icon!, size: 16, color: t.accentText),
        // The label runs on to a second line before it would be cut (a
        // tile's half of a phone at a large text size).
        Expanded(
          child: fluent2Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.caption1.c(t.textSecondary),
          ),
        ),
      ],
    );
    final figureText = Text.rich(
      TextSpan(
        children: [
          fluent2Span(context, value, style: figure),
          if (unit != null)
            fluent2Span(
              context,
              unit!,
              before: ' ',
              style: t.body1.c(t.textSecondary),
            ),
        ],
      ),
      maxLines: 1,
      softWrap: false,
    );
    // The words a screen reader hears; null where a part is not a [Text].
    final heardLabel = fluent2PlainText(label);
    final heardFigure = fluent2PlainText(value);
    final heardValue = heardFigure == null
        ? null
        : [heardFigure, ?fluent2PlainText(unit)].join(' ');
    final onRawStat = heardLabel != null && heardValue != null;
    // A figure is never cut: where it does not fit (a large text size, a
    // narrow tile) it is drawn smaller, whole, its baseline with it.
    final number = onRawStat
        ? RawStatValue(
            fit: true,
            alignment: AlignmentDirectional.centerStart,
            child: figureText,
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: figureText,
          );
    final badge = d == null
        ? null
        : Fluent2LabelBadge(
            label: d.child ?? Text(d.text),
            icon: Fluent2Icon(
              d.up ? Fluent2Icons.arrowUp : Fluent2Icons.arrowDown,
            ),
            appearance: Fluent2BadgeAppearance.tint,
            color: d.isGood
                ? Fluent2BadgeColor.success
                : Fluent2BadgeColor.danger,
          );
    final line = trend;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        head,
        SizedBox(height: t.spacing.xs),
        Wrap(
          spacing: t.spacing.s,
          runSpacing: t.spacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [number, ?badge],
        ),
        if (caption != null) ...[
          SizedBox(height: t.spacing.xxs),
          fluent2Text(
            caption!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.caption1.c(t.textTertiary),
          ),
        ],
        if (line != null && line.length > 1) ...[
          SizedBox(height: t.spacing.s),
          Fluent2Sparkline(
            values: line,
            area: true,
            height: 28,
            background: !framed
                ? null
                : fluent2OnWindows(t)
                ? Color.alphaBlend(
                    fluent2WinCardFill(t, Fluent2Press.rest),
                    fluent2SolidBackground(t),
                  )
                : t.colors.neutralCardBackground,
          ),
        ],
      ],
    );
    final caption0 = caption;
    // One node: the label as its name, the figure, the change and the
    // caption as its value (RawStat), where the label and figure have words.
    final Widget content = onRawStat
        ? RawStat(
            label: heardLabel,
            value: heardValue,
            change: d == null ? null : _unsigned(d.text),
            trend: d == null
                ? null
                : d.up
                ? RawStatTrend.up
                : RawStatTrend.down,
            increaseIsPositive: d == null || d.isGood == d.up,
            history: line,
            footnote: caption0 == null ? null : fluent2PlainText(caption0),
            builder: (context, _) => body,
          )
        : Semantics(
            label: [
              ?fluent2PlainText(label),
              [?fluent2PlainText(value), ?fluent2PlainText(unit)].join(' '),
              if (d != null) d.text,
              if (caption0 != null) ?fluent2PlainText(caption0),
            ].join(', '),
            excludeSemantics: true,
            child: body,
          );
    if (!framed) return content;
    // On Windows, WinUI's card ([fluent2WinCardFill]): no shadow.
    final windows = fluent2OnWindows(t);
    Widget card(Fluent2Press press) => Container(
      padding: EdgeInsets.all(t.spacing.m),
      decoration: RawBoxDecoration(
        color: windows
            ? fluent2WinCardFill(t, press)
            : press.pick(
                t.colors.neutralCardBackground,
                t.colors.neutralCardBackgroundHover,
                t.colors.neutralCardBackgroundPressed,
              ),
        borderRadius: BorderRadius.circular(t.radiusMedium),
        border: Border.all(
          color: windows
              ? Fluent2WinColors.of(t).cardStrokeColorDefault
              : t.isDark
              ? fluent2Step(t, t.colors.neutralStroke2)
              : t.colors.transparentStroke,
        ),
        boxShadow: windows
            ? null
            : fluent2Shadows(
                Fluent2StyleOf(
                  [style, t.components.stat],
                  {
                    if (press == Fluent2Press.hover) WidgetState.hovered,
                    if (press == Fluent2Press.pressed) WidgetState.pressed,
                  },
                ),
                t.shadows.shadow4,
              ),
      ),
      child: content,
    );
    final tap = onPressed;
    if (tap == null) return card(Fluent2Press.rest);
    // The card is a button that says the stat's sentence as its own.
    return MergeSemantics(
      child: Fluent2Pressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: tap,
        excludeChild: false,
        builder: (context, states) => card(states.press),
      ),
    );
  }

  // A change's words without their sign: RawStat says the direction.
  static String _unsigned(String text) =>
      text.replaceFirst(RegExp(r'^\s*[+\-−]\s*'), '');

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('label', label))
      ..add(fluent2WidgetProperty('value', value))
      ..add(fluent2WidgetProperty('unit', unit, defaultValue: null))
      ..add(
        DiagnosticsProperty<Fluent2StatDelta>(
          'delta',
          delta,
          defaultValue: null,
        ),
      )
      ..add(fluent2WidgetProperty('caption', caption, defaultValue: null))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(IterableProperty<double>('trend', trend, defaultValue: null))
      ..add(
        EnumProperty<Fluent2StatSize>(
          'size',
          size,
          defaultValue: Fluent2StatSize.medium,
        ),
      )
      ..add(FlagProperty('framed', value: framed, ifFalse: 'framed: false'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A text in a [Fluent2MetaLine].
///
/// ```dart
/// Fluent2MetaItem('Edited 2h ago', icon: Fluent2Icon(Fluent2Icons.clock), keepOnPhone: true)
/// ```
@immutable
class Fluent2MetaItem {
  /// An item with [text].
  const Fluent2MetaItem(
    this.text, {
    this.child,
    this.icon,
    this.keepOnPhone = false,
  });

  /// The text.
  final String text;

  /// Shown instead of [text], which still names it for a screen reader.
  final Widget? child;

  /// An icon before [text].
  final Widget? icon;

  /// Whether it stays whole while the others are cut off when the line is too long.
  final bool keepOnPhone;
}

/// The sign between the items of a [Fluent2MetaLine].
enum Fluent2MetaSeparator {
  /// A small dot, the default.
  dot,

  /// A larger dot.
  bullet,
}

/// A few facts on one line, such as "Kai Tanaka · Edited 2h ago · 4 comments".
///
/// ```dart
/// Fluent2MetaLine(items: const [Fluent2MetaItem('Kai Tanaka', icon: Fluent2Icon(Fluent2Icons.person)), Fluent2MetaItem('Edited 2h ago', keepOnPhone: true)])
/// ```
class Fluent2MetaLine extends StatelessWidget {
  /// A line with [items].
  const Fluent2MetaLine({
    required this.items,
    this.separator = Fluent2MetaSeparator.dot,
    this.style,
    super.key,
  });

  /// The items, in order.
  final List<Fluent2MetaItem> items;

  /// The sign between the items.
  final Fluent2MetaSeparator separator;

  /// Its style, over [Fluent2ComponentThemes.stat], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.stat],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final mark = separator == Fluent2MetaSeparator.dot ? '·' : '•';
    Widget item(Fluent2MetaItem i) {
      final words = fluent2Text(
        i.child ?? Text(i.text),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: t.caption1.c(t.textSecondary),
      );
      if (i.icon == null) return words;
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: t.spacing.xs,
        children: [
          fluent2IconSlot(i.icon!, size: 12, color: t.textTertiary),
          Flexible(child: words),
        ],
      );
    }

    final style = t.caption1.c(t.textSecondary);
    return Semantics(
      label: items.map((i) => i.text).join(', '),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          // The kept items stay whole while they and the marks fit; past
          // that every item shortens, so the line never overflows.
          final scaler = MediaQuery.textScalerOf(context);
          final direction = Directionality.of(context);
          double natural(String text) {
            final painter = TextPainter(
              text: TextSpan(text: text, style: style),
              textScaler: scaler,
              textDirection: direction,
              maxLines: 1,
            )..layout();
            final w = painter.width;
            painter.dispose();
            return w;
          }

          var fixed = 0.0;
          for (final (n, i) in items.indexed) {
            if (n > 0) fixed += natural(mark) + t.spacing.xs * 2;
            if (i.keepOnPhone) {
              fixed += natural(i.text) + (i.icon == null ? 0 : 16);
            }
          }
          final keepWhole = fixed <= box.maxWidth;
          // At a large text size the items run on to more lines, each whole,
          // rather than shrink to a letter; each mark rides the item before
          // it, so no line starts with one.
          final size = style.fontSize ?? 12;
          if (scaler.scale(size) > size * 1.3) {
            return Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (n, i) in items.indexed)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: item(i)),
                      if (n < items.length - 1)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: t.spacing.xs,
                          ),
                          child: Text(
                            mark,
                            style: t.caption1.c(t.textTertiary),
                          ),
                        ),
                    ],
                  ),
              ],
            );
          }
          return Row(
            children: [
              for (final (n, i) in items.indexed) ...[
                if (n > 0)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: t.spacing.xs),
                    child: Text(mark, style: t.caption1.c(t.textTertiary)),
                  ),
                if (i.keepOnPhone && keepWhole)
                  item(i)
                else
                  Flexible(child: item(i)),
              ],
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2MetaItem>('items', items))
      ..add(
        EnumProperty<Fluent2MetaSeparator>(
          'separator',
          separator,
          defaultValue: Fluent2MetaSeparator.dot,
        ),
      );
  }
}

/// A number that counts up or down to its new [value].
///
/// ```dart
/// Fluent2Counter(value: 1284, from: 0, style: Fluent2CounterStyle.title1)
/// ```
class Fluent2Counter extends StatelessWidget {
  /// A number that counts to [value].
  const Fluent2Counter({
    required this.value,
    this.from,
    this.format,
    this.style = Fluent2CounterStyle.title1,
    this.color,
    super.key,
  });

  /// The number.
  final double value;

  /// The number to start from at first; when null, it doesn't count at first.
  final double? from;

  /// Writes the number as text; when null, a whole number as the app's language writes it.
  final String Function(double value)? format;

  /// The size of the text.
  final Fluent2CounterStyle style;

  /// The colour; the text colour when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final type = switch (style) {
      Fluent2CounterStyle.body1Strong => t.body1Strong,
      Fluent2CounterStyle.subtitle1 => t.subtitle1,
      Fluent2CounterStyle.title1 => t.title1,
      Fluent2CounterStyle.largeTitle => t.largeTitle,
    }.figuresIn(t).c(color ?? t.textPrimary);
    final say =
        format ??
        (double v) =>
            RawWidgetsLocalizations.of(context).formatDecimal(v.round());
    return Semantics(
      label: say(value),
      liveRegion: true,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: from ?? value, end: value),
        duration: Fluent2Motion.on(context)
            ? t.motion.ultraSlow
            : Duration.zero,
        curve: t.motion.decelerateMid,
        // Never cut: drawn smaller, whole, where it does not fit.
        builder: (context, shown, _) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(say(shown), maxLines: 1, style: type),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('from', from, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)?>.has(
          'format',
          format,
        ),
      )
      ..add(
        EnumProperty<Fluent2CounterStyle>(
          'style',
          style,
          defaultValue: Fluent2CounterStyle.title1,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// The size of a [Fluent2Counter].
enum Fluent2CounterStyle {
  /// 14, semibold.
  body1Strong,

  /// 20, semibold.
  subtitle1,

  /// 32, semibold.
  title1,

  /// 40, semibold.
  largeTitle,
}
