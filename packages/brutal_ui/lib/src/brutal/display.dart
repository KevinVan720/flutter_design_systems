/// Brutal's display parts, each drawn whole in flat ruled shapes: a
/// disclosure, its group and the accordion, a plain table, a description list, a
/// timeline, square avatars and their pile, a count badge, media with its
/// fallback, a skeleton and a meter.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'lists.dart';
import 'localizations.dart';
import 'options.dart';
import 'shared/chart_marks.dart';
import 'shared/glyph_slot.dart';
import 'shared/keyed_row.dart';
import 'shared/pointer_rule.dart';
import 'shared/slot.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

bool _still(BuildContext context) => rawReduceMotionOf(context);

/// A heading that opens to show [child] under it: a row with a square
/// cell holding a plus (a minus while open). A press anywhere on the row,
/// Enter or Space toggles it.
///
/// Give [expanded] to hold it from outside; otherwise it keeps its own,
/// starting at [initiallyExpanded]. Stack several in a
/// [BrutalDisclosureGroup], or in a [BrutalAccordion] that holds which are
/// open by each one's [value]; there the arrows move between the headings.
///
/// A screen reader hears the heading as a button that says whether it is
/// expanded, a heading too in a group or at a [headingLevel]; the open part
/// is a region named by the heading's words.
///
/// Reads [style]'s `fill` (the heading while pressed), `foreground`,
/// `padding`, `minimumSize` (the heading's least height) and `textStyle`
/// (the title) in its states, open counted as selected, then
/// [BrutalThemeData.disclosureStyle]'s.
///
/// ```dart
/// BrutalDisclosure(title: Text('Refunds'), child: Text('Up to a day before.'))
/// ```
class BrutalDisclosure extends StatefulWidget {
  /// A disclosure headed [title] over [child].
  const BrutalDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.value,
    this.headingLevel,
    this.style,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// The heading.
  final Widget title;

  /// A line under the heading, in the muted text colour.
  final Widget? subtitle;

  /// What it shows when open.
  final Widget child;

  /// Whether it is open, held from outside; null keeps its own.
  final bool? expanded;

  /// Where its own state starts.
  final bool initiallyExpanded;

  /// Called with the state a press asks for.
  final ValueChanged<bool>? onExpansionChanged;

  /// Its name in a [BrutalAccordion]'s open set; null keeps its own state.
  final Object? value;

  /// The heading's level to a screen reader, 1 to 6, where the page's
  /// outline places it. Null: a heading with no level in a group, none
  /// alone.
  final int? headingLevel;

  /// Its style, over [BrutalThemeData.disclosureStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  State<BrutalDisclosure> createState() => _BrutalDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(FlagProperty('expanded', value: expanded, ifTrue: 'expanded'))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _BrutalDisclosureState extends State<BrutalDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final title = brutalTextOf(widget.title);
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: _InGroup.of(context) || widget.headingLevel != null,
      headingLevel: widget.headingLevel,
      regionLabel: title,
      motion: _still(context)
          ? RawMotion.none
          : const RawMotion.timed(
              duration: Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
            ),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        mouseCursor: brutalCursor([widget.style, theme.disclosureStyle]),
        onPressed: details.toggle,
        builder: (context, states, _) {
          final lit = states.contains(WidgetState.pressed);
          final layered = RawStyleOf(
            [widget.style, theme.disclosureStyle],
            {...states, if (details.isExpanded) WidgetState.selected},
          );
          final ink =
              layered.foregroundColor ??
              (lit
                  ? c.onColor(layered.backgroundColor ?? c.foreground)
                  : c.foreground);
          return AnimatedBrutalSurface(
            motion: BrutalTheme.of(context).motion.color,
            // In a group, a cell of its frame (family rule 8).
            decoration: _InGroup.of(context)
                ? layered.formCell(
                    context,
                    BrutalSurfaceDecoration(
                      fill: lit
                          ? (layered.backgroundColor ?? c.foreground)
                          : c.foreground.withValues(alpha: 0),
                      border: c.foreground.withValues(alpha: 0),
                      foreground: ink,
                      borderWidth: 0,
                    ),
                    own: RawStyleOf([widget.style], states),
                  )
                : layered.form(
                    BrutalSurfaceDecoration(
                      fill: lit
                          ? (layered.backgroundColor ?? c.foreground)
                          : c.foreground.withValues(alpha: 0),
                      border: c.foreground.withValues(alpha: 0),
                      foreground: ink,
                      borderWidth: 0,
                    ),
                  ),
            builder: (context, now) => BrutalCellMark(
              states,
              focus: now,
              ink: now,
              child: ConstrainedBox(
                constraints: layered.boxOf(
                  BoxConstraints(
                    minHeight:
                        layered.minimumSize?.height ?? theme.controlHeight + 8,
                  ),
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: BrutalSpacing.regular,
                        vertical: BrutalSpacing.medium,
                      ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            brutalSlot(
                              widget.title,
                              layered.text(t.label).copyWith(color: now),
                              (w, s) => Text(w, style: s),
                            ),
                            if (widget.subtitle != null)
                              brutalSlot(
                                widget.subtitle!,
                                t.secondary.copyWith(
                                  color: (now == ink) == lit
                                      ? c.paper
                                      : c.textMuted,
                                ),
                                (w, s) => Text(w, style: s),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: BrutalSpacing.medium),
                      _PlusCell(
                        open: details.isExpanded,
                        ink: now,
                        width: theme.borderWidth,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bodyBuilder: (context, details) => ClipRect(
        child: AnimatedBuilder(
          animation: details.animation,
          builder: (context, body) => Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: body,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrutalRule(color: c.foreground),
              Padding(
                padding: const EdgeInsets.all(BrutalSpacing.regular),
                child: DefaultTextStyle.merge(
                  style: t.body.copyWith(color: c.foreground),
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A 28 px ruled square holding a plus, its upright gone while open.
class _PlusCell extends StatelessWidget {
  const _PlusCell({required this.open, required this.ink, required this.width});

  final bool open;
  final Color ink;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 28,
    child: DecoratedBox(
      decoration: brutalFrame(BrutalTheme.of(context), ink, width),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(width: 12, height: 2, child: ColoredBox(color: ink)),
          if (!open)
            SizedBox(width: 2, height: 12, child: ColoredBox(color: ink)),
        ],
      ),
    ),
  );
}

/// Disclosures stacked in one ruled box, a rule between each.
///
/// Each keeps its own state. Each heading is a Tab stop; while one has the
/// focus, Down and Up move to the next and the previous heading, round the
/// ends, and Home and End to the first and the last. Each is a heading to a
/// screen reader. For one open at a time, or open state held by value, use a
/// [BrutalAccordion].
///
/// Reads [style]'s `fill` and `edge` (the box and its rules), then
/// [BrutalThemeData.disclosureStyle]'s.
///
/// ```dart
/// BrutalDisclosureGroup(children: [BrutalDisclosure(title: Text('A'), child: a)])
/// ```
class BrutalDisclosureGroup extends StatelessWidget {
  /// A box of [children].
  const BrutalDisclosureGroup({super.key, required this.children, this.style});

  /// The disclosures, top to bottom.
  final List<BrutalDisclosure> children;

  /// Its style, over [BrutalThemeData.disclosureStyle].
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawAccordion<Object?>(
    child: _DisclosureBox(style: style, children: children),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalDisclosure>('children', children))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// An accordion: [children] ([BrutalDisclosure]s, each with its own
/// [BrutalDisclosure.value]) stacked in one ruled box, a rule between each,
/// as a [BrutalDisclosureGroup] stacks them. One or several open at once
/// ([multiple]); the open one shuts again when [collapsible]. Which are open
/// is the caller's ([expanded], told through [onExpansionChanged]) or the
/// accordion's own from [initiallyExpanded].
///
/// Each heading is a Tab stop; while one has the focus, Down and Up move to
/// the next and the previous heading, round the ends, and Home and End to
/// the first and the last. Each is a heading to a screen reader.
///
/// Reads [style] as [BrutalDisclosureGroup] does.
///
/// ```dart
/// BrutalAccordion<String>(multiple: false, initiallyExpanded: const {'refunds'}, children: const [BrutalDisclosure(value: 'refunds', title: Text('Refunds'), child: Text('Up to a day before.')), BrutalDisclosure(value: 'access', title: Text('Access'), child: Text('Step-free from the side door.'))])
/// ```
class BrutalAccordion<T> extends StatelessWidget {
  /// An accordion of [children].
  const BrutalAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.style,
  }) : assert(
         collapsible || !multiple,
         'every part of a multiple accordion can shut',
       );

  /// The disclosures, top to bottom, each with a value.
  final List<BrutalDisclosure> children;

  /// The open disclosures' values, the caller's; null: its own, from
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The disclosures open at first, by value.
  final Set<T> initiallyExpanded;

  /// Called with the open disclosures' values after a press.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one may stand open.
  final bool multiple;

  /// Whether the open one may be shut again (with none open after).
  final bool collapsible;

  /// Its style, over [BrutalThemeData.disclosureStyle].
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _DisclosureBox(style: style, children: children),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalDisclosure>('children', children))
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'collapsible: false',
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// Disclosures in one ruled box, a rule between each: a group's and an
// accordion's.
class _DisclosureBox extends StatelessWidget {
  const _DisclosureBox({required this.children, required this.style});

  final List<BrutalDisclosure> children;
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.disclosureStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    return BrutalSurface(
      clipBehavior: Clip.antiAlias,
      decoration: layered.form(
        BrutalSurfaceDecoration(
          fill: layered.backgroundColor ?? c.surface,
          border: rule,
          foreground: c.foreground,
        ),
      ),
      child: _InGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, d) in children.indexed) ...[
              if (i > 0) BrutalRule(color: rule),
              d,
            ],
          ],
        ),
      ),
    );
  }
}

/// One column of a [BrutalTable].
@immutable
class BrutalTableColumn {
  /// A column headed [label]; [numeric] sets it to the end in even
  /// figures, [flex] is its share of the width.
  const BrutalTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// The heading.
  final String label;

  /// Whether its cells are numbers: set to the end, in tabular figures.
  final bool numeric;

  /// Its share of the table's width.
  final double flex;
}

/// A plain table on a full grid of 2 px rules, its header row in the text colour.
/// Narrower than [minColumnWidth] a column, it scrolls sideways. A column
/// is never narrower than its widest figure (a numeric cell, whole) or
/// word, at the reader's text size: a time or a price never breaks, and
/// where they don't fit the table scrolls sideways, as Material's data
/// table does.
///
/// For sorting, selecting and pages, use [BrutalDataTable].
///
/// Reads [style]'s `fill` (the body), `edge` (the grid), `foreground` (the
/// body's words), `padding` (each cell's) and `textStyle` (the body's
/// words), then [BrutalThemeData.dataTableStyle]'s. The header row stays
/// text colour with paper words.
///
/// ```dart
/// BrutalTable(columns: [BrutalTableColumn('Night'), BrutalTableColumn('Sold', numeric: true)], rows: [['Friday', '212'], ['Saturday', '340']])
/// ```
class BrutalTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const BrutalTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minColumnWidth = 112,
    this.style,
  });

  /// The columns.
  final List<BrutalTableColumn> columns;

  /// The rows, a string per column.
  final List<List<String>> rows;

  /// The width under which a column stops shrinking and the table scrolls.
  final double minColumnWidth;

  /// Its style, over [BrutalThemeData.dataTableStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layered = RawStyleOf([style, theme.dataTableStyle], const {});
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: BrutalSpacing.medium,
          vertical: BrutalSpacing.medium,
        );
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    final words = layered.foregroundColor ?? c.foreground;
    // A numeric column's words are in even figures.
    TextStyle styled(BrutalTableColumn column, TextStyle style) =>
        column.numeric
        ? style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
        : style;
    Widget cell(
      String text,
      BrutalTableColumn column,
      TextStyle style, {
      String? said,
    }) => Padding(
      padding: pad,
      child: Text(
        text,
        semanticsLabel: said,
        textAlign: column.numeric ? TextAlign.end : TextAlign.start,
        style: styled(column, style),
      ),
    );
    final side = BorderSide(color: rule, width: theme.borderWidth);
    final header = t.caption.copyWith(color: c.paper);
    final body = layered.text(t.body).copyWith(color: words);
    // Each column's least width: its widest figure (a numeric cell, whole)
    // or word, as laid out, and the cell's padding.
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    double measure(String text, TextStyle style) {
      painter.text = TextSpan(text: text, style: style);
      painter.layout();
      return painter.width.ceilToDouble();
    }

    final breaks = RegExp(r'\s+');
    final least = [
      for (final (i, col) in columns.indexed)
        pad.horizontal +
            [
              for (final word
                  in theme
                      .letters(
                        col.label,
                        locale: Localizations.maybeLocaleOf(context),
                      )
                      .split(breaks))
                measure(word, styled(col, header)),
              for (final row in rows)
                if (i < row.length)
                  for (final piece
                      in col.numeric ? [row[i]] : row[i].split(breaks))
                    measure(piece, styled(col, body)),
            ].fold(0.0, math.max),
    ];
    painter.dispose();
    final needed =
        least.fold(0.0, (a, b) => a + b) +
        (columns.length - 1) * theme.borderWidth;
    // Its sizes hold it.
    return layered.constrain(
      LayoutBuilder(
        builder: (context, constraints) {
          final inner = constraints.maxWidth - 2 * theme.borderWidth;
          final floor = math.max(columns.length * minColumnWidth, needed);
          final width = inner.isFinite
              ? floor.clamp(inner, double.infinity)
              : floor;
          final table = Table(
            columnWidths: {
              for (final (i, col) in columns.indexed)
                i: MaxColumnWidth(
                  FixedColumnWidth(least[i]),
                  FlexColumnWidth(col.flex),
                ),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(horizontalInside: side, verticalInside: side),
            children: [
              TableRow(
                decoration: BoxDecoration(color: c.foreground),
                children: [
                  for (final col in columns)
                    Semantics(
                      header: true,
                      child: cell(
                        theme.letters(
                          col.label,
                          locale: Localizations.maybeLocaleOf(context),
                        ),
                        col,
                        header,
                        said: col.label,
                      ),
                    ),
                ],
              ),
              for (final row in rows)
                TableRow(
                  children: [
                    for (final (i, col) in columns.indexed)
                      cell(i < row.length ? row[i] : '', col, body),
                  ],
                ),
            ],
          );
          return BrutalSurface(
            clipBehavior: Clip.antiAlias,
            decoration: layered.form(
              BrutalSurfaceDecoration(
                fill: layered.backgroundColor ?? c.surface,
                border: rule,
                foreground: words,
              ),
            ),
            child: width > inner
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(width: width, child: table),
                  )
                : table,
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length));
  }
}

/// One term of a [BrutalDescriptionList] and what it says.
@immutable
class BrutalDescription {
  /// [term] described by [detail].
  const BrutalDescription(this.term, this.detail);

  /// The term, in the muted label.
  final Widget term;

  /// What it says.
  final Widget detail;
}

/// Terms and their details on rules: side by side from 400 wide, the term
/// over its detail below that.
///
/// Reads [style]'s `edge` (the rules), `foreground` (the details),
/// `padding` (each entry's) and `textStyle` (the details), then
/// [BrutalThemeData.descriptionListStyle]'s.
///
/// ```dart
/// BrutalDescriptionList(entries: [BrutalDescription(Text('Doors'), Text('19:30'))])
/// ```
class BrutalDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const BrutalDescriptionList({super.key, required this.entries, this.style});

  /// The terms, top to bottom.
  final List<BrutalDescription> entries;

  /// Its style, over [BrutalThemeData.descriptionListStyle].
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layered = RawStyleOf([style, theme.descriptionListStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    // Its sizes hold it.
    return layered.constrain(
      LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 400;
          Widget entry(BrutalDescription e) {
            final term = brutalSlot(
              e.term,
              t.caption.copyWith(color: c.textMuted),
              (w, s) => Text(
                theme.letters(w, locale: Localizations.maybeLocaleOf(context)),
                semanticsLabel: w,
                style: s,
              ),
            );
            final detail = brutalSlot(
              e.detail,
              layered
                  .text(t.body)
                  .copyWith(color: layered.foregroundColor ?? c.foreground),
              (w, s) => Text(w, style: s),
            );
            return MergeSemantics(
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(vertical: BrutalSpacing.medium),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          SizedBox(width: 160, child: term),
                          const SizedBox(width: BrutalSpacing.regular),
                          Expanded(child: detail),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          term,
                          const SizedBox(height: BrutalSpacing.tight),
                          detail,
                        ],
                      ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrutalRule(color: rule),
              for (final e in entries) ...[entry(e), BrutalRule(color: rule)],
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalDescription>('entries', entries))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// One stop on a [BrutalTimeline].
@immutable
class BrutalTimelineEntry {
  /// A stop called [title], at [time], with [body] under it.
  const BrutalTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = false,
    this.mark,
  });

  /// What happened, or will.
  final Widget title;

  /// When, in the caption over the title.
  final Widget? time;

  /// More words under the title.
  final Widget? body;

  /// Whether it has happened: its square filled with text colour.
  final bool done;

  /// A small mark in the square's place, 20 across at the reader's normal text
  /// size: a `BrutalWorkMark`. [done] isn't shown then.
  final Widget? mark;
}

/// Stops down a 2 px rule, each on a square: text colour once done, open while to
/// come, and the first one to come in the signal colour.
///
/// Reads [style]'s `edge` (the rule and the squares'), `fill` (a done
/// square), `foreground` (the titles) and `textStyle` (the titles), then
/// [BrutalThemeData.timelineStyle]'s.
///
/// ```dart
/// BrutalTimeline(entries: [BrutalTimelineEntry(title: Text('Doors'), time: Text('19:30'), done: true)])
/// ```
class BrutalTimeline extends StatelessWidget {
  /// A timeline of [entries], first to last.
  const BrutalTimeline({super.key, required this.entries, this.style});

  /// The stops.
  final List<BrutalTimelineEntry> entries;

  /// Its style, over [BrutalThemeData.timelineStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    final next = entries.indexWhere((e) => !e.done && e.mark == null);
    final box = layered.squareOf(16);
    final wide = entries.any((e) => e.mark != null)
        ? math.max(box, MediaQuery.textScalerOf(context).scale(20) + 4)
        : box;
    // Its sizes hold it.
    return layered.constrain(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, e) in entries.indexed)
            MergeSemantics(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: math.max(24, wide),
                      child: Column(
                        children: [
                          const SizedBox(height: BrutalSpacing.tight),
                          e.mark ??
                              SizedBox.square(
                                dimension: box,
                                child: DecoratedBox(
                                  decoration: brutalFrame(
                                    theme,
                                    rule,
                                    theme.borderWidth,
                                    shape: layered.outlineIn(theme),
                                    fill: e.done
                                        ? (layered.backgroundColor ??
                                              c.foreground)
                                        : i == next
                                        ? c.signal
                                        : c.surface,
                                  ),
                                ),
                              ),
                          if (i < entries.length - 1)
                            Expanded(
                              child: SizedBox(
                                width: theme.borderWidth,
                                child: ColoredBox(color: rule),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: BrutalSpacing.medium),
                    Expanded(
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            EdgeInsets.only(
                              bottom: i < entries.length - 1
                                  ? BrutalSpacing.large
                                  : 0,
                            ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (e.time != null)
                              brutalSlot(
                                e.time!,
                                t.caption.copyWith(color: c.textMuted),
                                (w, s) => Text(
                                  theme.letters(
                                    w,
                                    locale: Localizations.maybeLocaleOf(
                                      context,
                                    ),
                                  ),
                                  semanticsLabel: w,
                                  style: s,
                                ),
                              ),
                            brutalSlot(
                              e.title,
                              layered
                                  .text(t.label)
                                  .copyWith(
                                    color:
                                        layered.foregroundColor ?? c.foreground,
                                  ),
                              (w, s) => Text(w, style: s),
                            ),
                            if (e.body != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: BrutalSpacing.tight,
                                ),
                                child: brutalSlot(
                                  e.body!,
                                  t.secondary.copyWith(color: c.textMuted),
                                  (w, s) => Text(w, style: s),
                                ),
                              ),
                            if (e.done && e.mark == null)
                              Semantics(
                                label: BrutalLocalizations.of(context)
                                    .doneLabel,
                                child: const SizedBox(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalTimelineEntry>('entries', entries))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// An avatar's side: it grows with text up to twice its size.
double _avatarSide(BuildContext context, RawStyleOf layered, double size) =>
    layered.squareOf(
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2).scale(size),
    );

// Initials in an avatar [side] wide.
TextStyle _avatarLetters(
  BrutalThemeData theme,
  RawStyleOf layered,
  double side,
) => layered
    .text(theme.textTheme.label)
    .copyWith(fontSize: (side * 0.38).clamp(10, 56), height: 1);

/// A person as a square: their picture, or their initials on a block
/// colour picked from their name (the same name, the same colour), in a
/// 2 px rule.
///
/// Reads [style]'s `fill` (in place of the block picked from the name; the
/// initials then take black or white by contrast), `edge`, `foreground`
/// and `textStyle` (the initials), then [BrutalThemeData.avatarStyle]'s.
///
/// ```dart
/// BrutalAvatar(name: 'Ines Okafor')
/// ```
class BrutalAvatar extends StatelessWidget {
  /// [name]'s square, [size] on a side.
  const BrutalAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.style,
  });

  /// Whose it is: read by a screen reader, and the initials.
  final String name;

  /// Their picture; null, or one that fails, shows the initials.
  final ImageProvider? image;

  /// The side at the reader's text size; larger text grows it, up to
  /// twice, its letters with it.
  final double size;

  /// Its style, over [BrutalThemeData.avatarStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final BrutalStyle? style;

  /// The initials of [name]: the first letters of its first and last words.
  /// In capitals, [locale]'s ([upperCaseFor]).
  static String initialsOf(String name, {Locale? locale}) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '?';
    final first = words.first.characters.first;
    if (words.length == 1) return upperCaseFor(first, locale);
    return upperCaseFor(first, locale) +
        upperCaseFor(words.last.characters.first, locale);
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final blocks = c.blocks;
    final fill =
        layered.backgroundColor ??
        blocks[name.codeUnits.fold(0, (a, b) => a + b) % 4];
    final words = layered.foregroundColor ?? c.onColor(fill);
    // It grows with text up to twice its side, its letters with it, so they
    // stay inside its square.
    final side = _avatarSide(context, layered, size);
    final initials = Center(
      child: RawCapCenter(
        capHeightFactor: BrutalTheme.of(context).capHeightFactor,
        child: Text(
          initialsOf(name, locale: Localizations.maybeLocaleOf(context)),
          maxLines: 1,
          textScaler: TextScaler.noScaling,
          style: _avatarLetters(theme, layered, side).copyWith(color: words),
        ),
      ),
    );
    return Semantics(
      label: name,
      image: image != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: BrutalSurface(
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill: fill,
              border:
                  layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
              foreground: words,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: image == null
              ? initials
              : Image(
                  image: image!,
                  fit: BoxFit.cover,
                  width: side,
                  height: side,
                  errorBuilder: (_, _, _) => initials,
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size));
  }
}

/// A pile of [avatars], each over the last by a quarter, less where it would
/// cover a letter; past [max] the rest counted on a text-coloured square.
///
/// Its avatars read [BrutalThemeData.avatarStyle] as each does; the count
/// square reads [style]'s `fill`, `edge` and `foreground`, then
/// [BrutalThemeData.avatarStyle]'s, text colour with paper words when neither
/// gives them.
///
/// ```dart
/// BrutalAvatarGroup(avatars: [for (final n in names) BrutalAvatar(name: n)])
/// ```
class BrutalAvatarGroup extends StatelessWidget {
  /// A pile of [avatars].
  const BrutalAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = 40,
    this.style,
  }) : assert(max > 0);

  /// The people.
  final List<BrutalAvatar> avatars;

  /// How many show before the count.
  final int max;

  /// Each square's side.
  final double size;

  /// The count square's style, over [BrutalThemeData.avatarStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final countFill = layered.backgroundColor ?? c.foreground;
    final countWords = layered.foregroundColor ?? c.onColor(countFill);
    final shown = avatars.take(max).toList();
    final more = avatars.length - shown.length;
    // Its sizes set each avatar's side, which grows with text as a lone one's.
    final side = _avatarSide(context, layered, size);
    final count = shown.length + (more > 0 ? 1 : 0);
    final step = avatarGroupStep(
      context,
      step: side * 0.75,
      size: side,
      ring: 0,
      // A black letter so near a black rule would touch it to the eye.
      clearance: 2,
      initials: [
        for (final (i, a) in shown.indexed)
          if (i < count - 1 && a.image == null)
            (
              BrutalAvatar.initialsOf(
                a.name,
                locale: Localizations.maybeLocaleOf(context),
              ),
              _avatarLetters(
                theme,
                RawStyleOf([a.style, theme.avatarStyle], const {}),
                side,
              ),
            ),
      ],
    );
    final names = [for (final a in shown) a.name];
    final label = more > 0
        ? BrutalLocalizations.of(context).andMore(names.join(', '), more)
        : names.join(', ');
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: count == 0 ? 0 : side + step * (count - 1),
        height: side,
        child: Stack(
          children: [
            for (final (i, a) in shown.indexed)
              PositionedDirectional(
                start: step * i,
                top: 0,
                child: BrutalAvatar(
                  name: a.name,
                  image: a.image,
                  style: RawStyle.layered([
                    a.style,
                    RawStyle.from(fixedSize: Size.square(side)),
                  ]),
                ),
              ),
            if (more > 0)
              PositionedDirectional(
                start: step * shown.length,
                top: 0,
                child: SizedBox.square(
                  dimension: side,
                  child: BrutalSurface(
                    decoration: layered.form(
                      BrutalSurfaceDecoration(
                        fill: countFill,
                        border:
                            layered.side?.color ??
                            layered.sideColor ??
                            theme.ruleColor,
                        foreground: countWords,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '+${RawWidgetsLocalizations.of(context).formatDecimal(more)}',
                        // "+2" in either direction.
                        textDirection: TextDirection.ltr,
                        maxLines: 1,
                        // It grows as far as the squares do.
                        textScaler: MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: 2),
                        style: layered
                            .text(theme.textTheme.caption)
                            .copyWith(color: countWords),
                      ),
                    ),
                  ),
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
      ..add(IterableProperty<BrutalAvatar>('avatars', avatars))
      ..add(IntProperty('max', max))
      ..add(DoubleProperty('size', size))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A count on a ruled signal square: on its own, or pinned over the top
/// end corner of [child]. Zero shows no square; past [maxCount] it reads
/// `99+`.
///
/// Reads [style]'s `fill` (the count then takes black or white by
/// contrast), `edge`, `foreground`, `padding`, `minimumSize` and
/// `textStyle`, then [BrutalThemeData.badgeStyle]'s.
///
/// ```dart
/// BrutalBadge(count: 3, child: Icon(LucideIcons.bell))
/// ```
class BrutalBadge extends StatelessWidget {
  /// A badge counting [count].
  const BrutalBadge({
    super.key,
    required this.count,
    this.child,
    this.maxCount = 99,
    this.semanticLabel,
    this.style,
  });

  /// The count.
  final int count;

  /// What it sits on; null stands it alone.
  final Widget? child;

  /// The highest count it shows.
  final int maxCount;

  /// What a screen reader hears for it, `3 new`, say; null reads the
  /// count.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.badgeStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.badgeStyle], const {});
    final fill = layered.backgroundColor ?? c.signal;
    final words =
        layered.foregroundColor ??
        (layered.backgroundColor == null ? c.onSignal : c.onColor(fill));
    final least = layered.minimumSize ?? const Size(22, 22);
    final digits = RawWidgetsLocalizations.of(context);
    final text = count > maxCount
        ? '${digits.formatDecimal(maxCount)}+'
        : digits.formatDecimal(count);
    final badge = Semantics(
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: layered.boxOf(
          BoxConstraints(minWidth: least.width, minHeight: least.height),
        ),
        child: BrutalSurface(
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill: fill,
              border:
                  layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
              foreground: words,
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: BrutalSpacing.tight),
            child: Center(
              widthFactor: 1,
              child: Text(
                text,
                maxLines: 1,
                style: layered
                    .text(theme.textTheme.caption)
                    .copyWith(
                      color: words,
                      height: 1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ),
          ),
        ),
      ),
    );
    if (child == null) return count <= 0 ? const SizedBox.shrink() : badge;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child!,
        if (count > 0) PositionedDirectional(top: -10, end: -12, child: badge),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('maxCount', maxCount))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A picture in a 2 px rule at [aspectRatio]; while it loads, and if it
/// fails, a ruled cross with an icon stands in its place.
///
/// Reads [style]'s `fill` (the background), `edge` (the frame), `foreground`
/// (the stand-in's cross and icon) and `iconSize`, then
/// [BrutalThemeData.mediaStyle]'s.
///
/// ```dart
/// BrutalMedia(image: NetworkImage(url), semanticLabel: 'The stage at night')
/// ```
class BrutalMedia extends StatelessWidget {
  /// A frame for [image].
  const BrutalMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// The picture; null shows the stand-in.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader.
  final String semanticLabel;

  /// Width over height.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// Its style, over [BrutalThemeData.mediaStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `iconSize`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.mediaStyle], const {});
    final ground = layered.backgroundColor ?? c.surface;
    final mark = layered.foregroundColor ?? c.textMuted;
    final standIn = CustomPaint(
      painter: _CrossPainter(mark, theme.borderWidth),
      child: Center(
        child: ColoredBox(
          color: ground,
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.all(BrutalSpacing.small),
            child: brutalGlyph(
              context,
              BrutalGlyph.image,
              size: layered.iconSize ?? 24,
              color: mark,
            ),
          ),
        ),
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: BrutalSurface(
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill: ground,
              border:
                  layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
              foreground: c.foreground,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: image == null
              ? standIn
              : Image(
                  image: image!,
                  fit: fit,
                  width: double.infinity,
                  height: double.infinity,
                  frameBuilder: (context, child, frame, sync) =>
                      sync || frame != null ? child : standIn,
                  errorBuilder: (_, _, _) => standIn,
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('aspectRatio', aspectRatio))
      ..add(DiagnosticsProperty<BoxFit>('fit', fit))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _CrossPainter extends CustomPainter {
  const _CrossPainter(this.color, this.width);

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    canvas
      ..drawLine(Offset.zero, Offset(size.width, size.height), paint)
      ..drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(_CrossPainter old) =>
      old.color != color || old.width != width;
}

/// A flat block in the disabled grey standing where content will come,
/// its tone breathing slowly (still when motion is reduced). Screen
/// readers skip it; label the region that holds it instead.
///
/// Reads [style]'s `fill`, then [BrutalThemeData.skeletonStyle]'s.
///
/// ```dart
/// BrutalSkeleton(height: 16, width: 180)
/// ```
class BrutalSkeleton extends StatefulWidget {
  /// A block [width] by [height]; a null width fills the row.
  const BrutalSkeleton({super.key, this.width, this.height = 16, this.style});

  /// Its width; null fills the width it is given (160 in a [Row], which gives
  /// none).
  final double? width;

  /// Its height.
  final double height;

  /// Its style, over [BrutalThemeData.skeletonStyle].
  ///
  /// Reads only `fill`, `minimumSize`, `maximumSize` and `fixedSize`.
  final BrutalStyle? style;

  /// Lines of text yet to come: [lines] blocks, the last one shorter.
  static Widget lines(int lines, {double height = 14}) => LimitedBox(
    maxWidth: 160,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < lines; i++) ...[
          if (i > 0) const SizedBox(height: BrutalSpacing.small),
          FractionallySizedBox(
            widthFactor: i == lines - 1 && lines > 1 ? 0.6 : 1,
            child: BrutalSkeleton(height: height),
          ),
        ],
      ],
    ),
  );

  @override
  State<BrutalSkeleton> createState() => _BrutalSkeletonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _BrutalSkeletonState extends State<BrutalSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  // From build: iOS's Reduce Motion changes arrive as a build, never as
  // didChangeDependencies (rawReduceMotionOf).
  void _sync() {
    if (!_still(context)) {
      if (!_breath.isAnimating) _breath.repeat(reverse: true);
    } else if (_breath.isAnimating || _breath.value != 1) {
      _breath
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    final theme = BrutalTheme.of(context);
    final look = RawStyleOf([widget.style, theme.skeletonStyle], const {});
    final fill = look.backgroundColor ?? theme.colors.disabled;
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.55, end: 1).animate(_breath),
        // Its sizes hold it.
        child: look.constrain(
          LimitedBox(
            maxWidth: widget.width ?? 160,
            child: SizedBox(
              width: widget.width ?? double.infinity,
              height: widget.height,
              child: ColoredBox(color: fill),
            ),
          ),
        ),
      ),
    );
  }
}

/// A measure on a known scale, a row of ruled cells filled with text colour up to
/// [value]; past [high] they fill with the danger colour. Unlike a
/// progress bar, it says how much, not how far along. What it measures in several
/// parts, each a block of its own colour, is a [BrutalMeter.parts].
///
/// Reads [style]'s `fill` (the empty cells), `edge` (the rules),
/// `foreground` (the full cells under [high]), `minimumSize` (the scale's
/// height) and `textStyle` (the label), then
/// [BrutalThemeData.meterStyle]'s.
///
/// ```dart
/// BrutalMeter(value: 0.82, label: Text('Capacity'), valueText: '410 of 500', high: 0.9)
/// ```
class BrutalMeter extends StatelessWidget {
  /// A meter at [value] of 0 to [max].
  const BrutalMeter({
    super.key,
    required this.value,
    required this.label,
    this.max = 1,
    this.high,
    this.valueText,
    this.cells = 10,
    this.style,
  }) : assert(max > 0),
       assert(cells > 0),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A meter of several [parts]: flat blocks in the chart's colours in one ruled
  /// row, and under it each one's name and amount.
  ///
  /// The pointer, a tap or the arrow keys pick a part: it stays a full block, and
  /// the others thin out to lines.
  ///
  /// ```dart
  /// BrutalMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB', valueText: '145 GB of 256 GB')
  /// ```
  const BrutalMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueText,
    this.style,
  }) : value = 0,
       max = 1,
       high = null,
       cells = 1;

  /// The parts, in order ([BrutalMeter.parts]); null: it measures one thing.
  final List<RawMeterPart>? parts;

  /// The whole the [parts] are of; null, or less than they are together: their
  /// sum.
  final double? total;

  /// What is left of [total], in words ("Free"), which makes it a part to pick
  /// as the others; null: only the empty row.
  final String? freeLabel;

  /// A part's value in words ("84.2 GB"); null: the reader's number alone.
  final String Function(double value)? formatValue;

  /// Whether each part's name and value stand under the row.
  final bool legend;

  /// Hears the part picked, by its place in [parts], or [parts]' length for what
  /// is free; null: none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The measure.
  final double value;

  /// What it measures.
  final Widget label;

  /// The top of the scale.
  final double max;

  /// From this value up, the cells fill with the danger colour.
  final double? high;

  /// The value in words; null shows the percent, or of [parts] nothing.
  final String? valueText;

  /// How many cells the scale has.
  final int cells;

  /// Its style, over [BrutalThemeData.meterStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _whole(context) : _several(context, parts!);

  // The label, and the figure at the end of its line, or under it where the two
  // don't fit beside each other.
  Widget _head(
    BuildContext context,
    RawStyleOf layered,
    String? words, {
    bool over = false,
  }) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: BrutalSpacing.small,
      children: [
        brutalSlot(
          label,
          layered.text(theme.textTheme.label).copyWith(color: c.foreground),
          (w, s) => Text(w, style: s),
        ),
        if (words != null)
          Text(
            words,
            style: theme.textTheme.secondary.copyWith(
              color: over ? c.danger : c.textMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }

  Widget _several(BuildContext context, List<RawMeterPart> parts) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.meterStyle], const {});
    final rule = layered.ruleColor(c) ?? theme.ruleColor;
    final empty = layered.backgroundColor ?? c.surface;
    return RawPartsMeter(
      parts: parts,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: brutalTextOf(label) ?? '',
      motion: theme.motion.color,
      builder: (context, details) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _head(context, layered, valueText),
          const SizedBox(height: BrutalSpacing.small),
          RawPartsMeterBar(
            child: SizedBox(
              height: layered
                  .sizeOf(Size(0, layered.minimumSize?.height ?? 28))
                  .height,
              child: BrutalSurface(
                clipBehavior: Clip.antiAlias,
                decoration: layered.form(
                  BrutalSurfaceDecoration(
                    fill: empty,
                    border: rule,
                    foreground: c.foreground,
                  ),
                ),
                child: CustomPaint(
                  painter: _PartsPainter(
                    parts: [
                      for (final (i, part) in details.parts.indexed)
                        (part.start, part.share, _blockOf(c, part, i), i),
                    ],
                    active: details.active,
                    rule: rule,
                    ground: empty,
                    weight: theme.borderWidth,
                    ratio: MediaQuery.devicePixelRatioOf(context),
                    direction: Directionality.of(context),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: BrutalSpacing.small),
            _PartsLegend(details: details, rule: rule, ground: empty),
          ],
        ],
      ),
    );
  }

  Widget _whole(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.meterStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    final f = (value / max).clamp(0.0, 1.0);
    final over = high != null && value >= high!;
    final full = (f * cells).round();
    final words =
        valueText ?? RawWidgetsLocalizations.of(context).formatPercent(f);
    return Semantics(
      label: brutalTextOf(label),
      value: words,
      excludeSemantics: brutalTextOf(label) != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _head(context, layered, words, over: over),
          const SizedBox(height: BrutalSpacing.small),
          SizedBox(
            height: layered
                .sizeOf(Size(0, layered.minimumSize?.height ?? 20))
                .height,
            child: BrutalSurface(
              clipBehavior: Clip.antiAlias,
              decoration: layered.form(
                BrutalSurfaceDecoration(
                  fill: layered.backgroundColor ?? c.surface,
                  border: rule,
                  foreground: c.foreground,
                ),
              ),
              // The cells and the rules between them on device pixels, so
              // every rule stands whole and as wide as the others; between
              // two full cells it is the meter's ground, as the empty cells
              // read as cells.
              child: CustomPaint(
                painter: _MeterCellsPainter(
                  cells: cells,
                  full: full,
                  fill: over
                      ? c.danger
                      : layered.foregroundColor ?? c.foreground,
                  rule: rule,
                  ground: layered.backgroundColor ?? c.surface,
                  weight: RawStyleOf([
                    theme.ruleStyle,
                  ], const {}).sizeOf(Size(theme.borderWidth, 0)).width,
                  ratio: MediaQuery.devicePixelRatioOf(context),
                  direction: Directionality.of(context),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('max', max))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      );
  }
}

// The colour of a meter's part: its own, or the chart's.
Color _blockOf(BrutalColors c, RawMeterPartDetails part, int i) =>
    part.color ?? brutalSeriesColor(c, i);

// Fills [box] for the [index]th part: a flat block; from the fifth on, where the
// colours come round again, with holes in it, so that no two look alike. [thin],
// it is slanted lines of its colour.
void _paintPart(
  Canvas canvas,
  Rect box,
  Color color,
  int index,
  Color ground, {
  bool thin = false,
}) {
  if (box.isEmpty) return;
  canvas
    ..save()
    ..clipRect(box);
  if (thin) {
    brutalPaintPattern(
      canvas,
      box,
      const BrutalShadow(fill: BrutalShadowFill.hatched, weight: 2, spacing: 6),
      color,
    );
  } else {
    canvas.drawRect(box, Paint()..color = color);
    if (index >= 4) {
      brutalPaintPattern(
        canvas,
        box,
        const BrutalShadow(
          fill: BrutalShadowFill.dotted,
          weight: 1.5,
          spacing: 6,
        ),
        ground,
      );
    }
  }
  canvas.restore();
}

// A meter's parts and the rules after them, each edge on a device pixel. With one
// picked the others are lines.
class _PartsPainter extends CustomPainter {
  const _PartsPainter({
    required this.parts,
    required this.active,
    required this.rule,
    required this.ground,
    required this.weight,
    required this.ratio,
    required this.direction,
  });

  final List<(double start, double share, Color color, int index)> parts;
  final int? active;
  final Color rule;
  final Color ground;
  final double weight;
  final double ratio;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    double snap(double x) => (x * ratio).roundToDouble() / ratio;
    final w = math.max(1 / ratio, snap(weight));
    Rect run(double from, double to) => direction == TextDirection.rtl
        ? Rect.fromLTRB(size.width - to, 0, size.width - from, size.height)
        : Rect.fromLTRB(from, 0, to, size.height);
    var from = 0.0;
    for (final (start, share, color, i) in parts) {
      if (share <= 0) continue;
      final to = math.min(
        math.max(from + 4, snap((start + share) * size.width)),
        size.width,
      );
      _paintPart(
        canvas,
        run(from, to),
        color,
        i,
        ground,
        thin: active != null && active != i,
      );
      if (to < size.width) {
        canvas.drawRect(run(to - w, to), Paint()..color = rule);
      }
      from = to;
    }
  }

  @override
  bool shouldRepaint(_PartsPainter old) =>
      !listEquals(old.parts, parts) ||
      old.active != active ||
      old.rule != rule ||
      old.ground != ground ||
      old.weight != weight ||
      old.ratio != ratio ||
      old.direction != direction;
}

// A meter's parts in words: a square of each colour, its name and its amount.
class _PartsLegend extends StatelessWidget {
  const _PartsLegend({
    required this.details,
    required this.rule,
    required this.ground,
  });

  final RawPartsMeterDetails details;
  final Color rule;
  final Color ground;

  @override
  Widget build(BuildContext context) {
    final all = [...details.parts, ?details.free];
    return LayoutBuilder(
      builder: (context, box) {
        // Two to a line where a name and its amount have the room.
        final two = box.maxWidth >= MediaQuery.textScalerOf(context).scale(380);
        final width = two
            ? (box.maxWidth - BrutalSpacing.regular) / 2
            : box.maxWidth;
        return Wrap(
          spacing: BrutalSpacing.regular,
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(width: width, child: _row(context, i, part)),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int i, RawMeterPartDetails part) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final free = i == details.parts.length;
    final words = theme.textTheme.secondary;
    return RawPartsMeterItem(
      index: i,
      child: CustomPaint(
        // The part picked has a rule round it, as a menu's row.
        foregroundPainter: details.active == i
            ? BrutalKeyedRowPainter(c.foreground)
            : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BrutalSpacing.small,
              vertical: BrutalSpacing.small,
            ),
            child: Row(
              spacing: BrutalSpacing.small,
              children: [
                SizedBox.square(
                  dimension: MediaQuery.textScalerOf(context).scale(14),
                  child: CustomPaint(
                    painter: _SwatchPainter(
                      free ? ground : _blockOf(c, part, i),
                      free ? 0 : i,
                      rule: rule,
                      ground: ground,
                      weight: theme.borderWidth,
                    ),
                  ),
                ),
                // The amount goes under its name where both have no room.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: BrutalSpacing.small,
                    children: [
                      Text(
                        part.label,
                        style: words.copyWith(color: c.foreground),
                      ),
                      Text(
                        part.valueText,
                        style: words.copyWith(
                          color: details.active == i
                              ? c.foreground
                              : c.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(
    this.color,
    this.index, {
    required this.rule,
    required this.ground,
    required this.weight,
  });

  final Color color;
  final int index;
  final Color rule;
  final Color ground;
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    _paintPart(canvas, box, color, index, ground);
    canvas.drawRect(
      box.deflate(weight / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..color = rule,
    );
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.color != color ||
      old.index != index ||
      old.rule != rule ||
      old.ground != ground ||
      old.weight != weight;
}

// A meter's cells and the rules between them, each edge on a device pixel:
// the full ones from the reading start in [fill], the rules between two full
// cells in [ground], the others in [rule].
class _MeterCellsPainter extends CustomPainter {
  _MeterCellsPainter({
    required this.cells,
    required this.full,
    required this.fill,
    required this.rule,
    required this.ground,
    required this.weight,
    required this.ratio,
    required this.direction,
  });

  final int cells;
  final int full;
  final Color fill;
  final Color rule;
  final Color ground;
  final double weight;
  final double ratio;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    double snap(double x) => (x * ratio).roundToDouble() / ratio;
    final w = math.max(1 / ratio, snap(weight));
    final cell = (size.width - (cells - 1) * w) / cells;
    // Where the rule after cell i starts.
    double ruleAt(int i) => snap((i + 1) * cell + i * w);
    void band(double from, double to, Color colour) {
      final rect = direction == TextDirection.rtl
          ? Rect.fromLTRB(size.width - to, 0, size.width - from, size.height)
          : Rect.fromLTRB(from, 0, to, size.height);
      canvas.drawRect(rect, Paint()..color = colour);
    }

    if (full > 0) {
      band(0, full >= cells ? size.width : ruleAt(full - 1), fill);
    }
    for (var i = 0; i < cells - 1; i++) {
      final at = ruleAt(i);
      band(at, at + w, i < full - 1 ? ground : rule);
    }
  }

  @override
  bool shouldRepaint(_MeterCellsPainter old) =>
      old.cells != cells ||
      old.full != full ||
      old.fill != fill ||
      old.rule != rule ||
      old.ground != ground ||
      old.weight != weight ||
      old.ratio != ratio ||
      old.direction != direction;
}

// A disclosure inside a group: its header is a cell of the group's frame.
class _InGroup extends InheritedWidget {
  const _InGroup({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InGroup>() != null;

  @override
  bool updateShouldNotify(_InGroup oldWidget) => false;
}
