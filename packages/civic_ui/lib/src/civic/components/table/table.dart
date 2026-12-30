import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../parts/triangle.dart';
import '../../parts/underline.dart';
import '../../theme.dart';
import '../inset/inset.dart';
import '../pagination/pagination.dart';

// A table's caller builds its controller and columns, and reads its sort
// and selection.
export 'package:ui_core/ui_core.dart'
    show
        RawDataTableSelection,
        RawSortDirection,
        RawDataColumn,
        RawDataTableController;

/// A table with a heading for each column, and rows that can be sorted and
/// selected.
///
/// The [controller] holds the columns and the rows; create it and dispose it
/// yourself. When the columns don't fit, each row becomes a block with the name
/// of each column.
///
/// ```dart
/// CivicTable<Map<String, String>>(
///   caption: Text('Permits in your household'),
///   controller: permits,
///   cellBuilder: (context, permit, column) => Text(permit[column.id] ?? ''),
/// )
/// ```
class CivicTable<R> extends StatelessWidget {
  /// A table of the rows in [controller].
  const CivicTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.detailBuilder,
    this.caption,
    this.selectable = false,
    this.onActivate,
    this.style,
  });

  /// The rows and the columns, and how they are sorted, selected and split into
  /// pages.
  final RawDataTableController<R> controller;

  /// Builds a cell.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// Builds more about a row, shown below it when the row is opened; null for a
  /// row without more.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// The title above the table.
  final Widget? caption;

  /// Whether rows can be selected.
  final bool selectable;

  /// Called when a row is pressed. With [selectable] a press selects the row,
  /// and only the Enter key calls this.
  final ValueChanged<R>? onActivate;

  /// Its style, over [CivicThemeData.tableStyle].
  ///
  /// Doesn't use `shape`, `borderRadius` and `corners`. Also uses
  /// `tapTargetSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final heading = caption;
    final own = RawStyleOf([style, t.tableStyle], const {});
    final names = text.label.merge(own.textStyle);
    final glyph = own.iconSize ?? _glyph;
    Widget table(BuildContext context, BoxConstraints constraints) {
      final columns = controller.columns;
      final scaler = MediaQuery.textScalerOf(context);
      // A column is at least as wide as its longest word, its name's or
      // (where a cell is words) a shown row's, so no word breaks inside;
      // past the room, each row stands as a block.
      final shown = controller.pageRows;
      final minimum = [
        for (final column in columns)
          math.max(
            _columnWidth(context, column, names, scaler),
            _cellsWidth(context, shown, column, text.body, scaler),
          ),
      ];
      final sum = minimum.fold<double>(0, (a, b) => a + b);
      final openWidth = detailBuilder == null
          ? 0.0
          : scaler.scale(CivicTriangle.size) + CivicSpacing.s12;
      final tickWidth =
          openWidth + (selectable ? _tick + CivicSpacing.s16 : 0.0);
      final stacked =
          constraints.hasBoundedWidth &&
          sum + tickWidth > constraints.maxWidth + 0.01;
      final width = math.max(
        constraints.hasBoundedWidth ? constraints.maxWidth : 0.0,
        sum + tickWidth,
      );
      final share = (width - tickWidth) / math.max(1, columns.length);
      final equal = minimum.every((w) => w <= share);
      Widget cell(int index, Widget child) => Expanded(
        flex: equal ? 1 : minimum[index].ceil(),
        child: Padding(
          padding:
              own.padding(Directionality.of(context)) ??
              const EdgeInsetsDirectional.only(
                top: CivicSpacing.s12,
                bottom: CivicSpacing.s12,
                end: CivicSpacing.s16,
              ),
          child: Align(
            alignment: columns[index].numeric
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: child,
          ),
        ),
      );
      Widget tick(bool on, Color ink) => Padding(
        padding: const EdgeInsetsDirectional.only(end: CivicSpacing.s16),
        child: SizedBox.square(
          dimension: _tick,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: ink, width: CivicMetrics.edge),
            ),
            child: on
                ? CivicGlyph(
                    RawGlyph.check,
                    size: glyph,
                    color: ink,
                    applyTextScaling: true,
                  )
                : null,
          ),
        ),
      );
      // The triangle a press opens the row by; a row with nothing inside keeps
      // its room. The row itself says whether it is open.
      Widget opener(RawDataRowDetails<R> row, Color ink) => SizedBox(
        width: openWidth,
        child: switch (row.toggleExpanded) {
          null => null,
          final toggle => ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: toggle,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: t.controlHeight),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CivicTriangle(
                      isOpen: row.isExpanded,
                      color: row.states.contains(WidgetState.focused)
                          ? ink
                          : t.action,
                    ),
                  ),
                ),
              ),
            ),
          ),
        },
      );
      // A row as a block: its first cell in bold, then each column's name
      // and its cell, the cell at the end where both fit on a line, under
      // the name where not.
      Widget block(
        RawDataRowDetails<R> row,
        List<Widget> cells,
        Color ink,
        double focus,
      ) {
        final name = Color.lerp(t.textSecondary, t.onFocus, focus)!;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: CivicSpacing.s12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (openWidth > 0)
                SizedBox(
                  height:
                      scaler.scale(text.label.fontSize ?? 16) *
                      (text.label.height ?? 1.3),
                  child: OverflowBox(
                    maxHeight: t.controlHeight,
                    maxWidth: openWidth,
                    child: opener(row, ink),
                  ),
                ),
              if (selectable) tick(row.selected, ink),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CivicSpacing.s4,
                  children: [
                    for (final (i, c) in cells.indexed)
                      if (i == 0)
                        DefaultTextStyle.merge(
                          style: text.label.copyWith(color: ink),
                          child: c,
                        )
                      else
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: CivicSpacing.s16,
                          children: [
                            Text(
                              columns[i].label,
                              style: text.body.copyWith(color: name),
                            ),
                            c,
                          ],
                        ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      final table = RawDataTable<R>(
        controller: controller,
        selectable: selectable,
        onActivate: onActivate,
        detailBuilder: detailBuilder,
        motion: t.motion.panel,
        // Beside the inset rule, as what a CivicDetails opens.
        detailRowBuilder: (context, row, detail, animation) => SizeTransition(
          sizeFactor: animation,
          alignment: Alignment.topCenter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: own.side ?? BorderSide(color: t.rule)),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: stacked ? 0 : openWidth,
                end: stacked ? 0 : CivicSpacing.s16,
                top: CivicSpacing.s4,
                bottom: CivicSpacing.s16,
              ),
              child: SizedBox(
                width: double.infinity,
                child: CivicInset(child: detail),
              ),
            ),
          ),
        ),
        headerRowBuilder: (context, cells) => DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom:
                  own.side ??
                  BorderSide(color: t.border, width: CivicMetrics.edge),
            ),
          ),
          child: stacked
              // Over blocks, only the names a press sorts by.
              ? Padding(
                  padding: const EdgeInsets.only(bottom: CivicSpacing.s8),
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: CivicSpacing.s24,
                      runSpacing: CivicSpacing.s8,
                      children: [
                        for (final (i, c) in cells.indexed)
                          if (columns[i].sortable) c,
                      ],
                    ),
                  ),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (tickWidth > 0) SizedBox(width: tickWidth),
                    for (final (i, c) in cells.indexed) cell(i, c),
                  ],
                ),
        ),
        headerBuilder: (context, column, sort, states) {
          if (!column.sortable) {
            return Text(
              column.label,
              style: names,
              textAlign: column.numeric ? TextAlign.end : null,
            );
          }
          final focused = states.contains(WidgetState.focused);
          return CivicSpringValue(
            value: focused ? 1 : 0,
            role: CivicMotionRole.focus,
            effects: true,
            builder: (context, focus, _) {
              // The words turn to ink as the plate comes up.
              final ink = Color.lerp(t.action, t.onFocus, focus)!;
              // The name takes a press over the platform's tap floor, on
              // its column's side.
              return RawTapTargetPadding(
                minSize: civicTapTarget(
                  context,
                  RawStyleOf([style, t.tableStyle], const {}),
                ),
                alignment: column.numeric
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: CustomPaint(
                  painter: CivicSurfacePainter(
                    fill: t.focus.withValues(alpha: 0),
                    edgeColor: t.onFocus,
                    edgeHeight: 0,
                    press: 0,
                    focus: focus,
                    focusColor: t.focus,
                    barColor: t.focusBar,
                    // The plate reaches past the words, as a link's does.
                    outset: CivicMetrics.edge,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: CivicMetrics.bar),
                    child: Wrap(
                      spacing: CivicSpacing.s4,
                      alignment: column.numeric
                          ? WrapAlignment.end
                          : WrapAlignment.start,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Right to left the line stands clear of Arabic's
                        // tails; under the focus the ink bar is the one line,
                        // the underline fading as the plate comes, as a
                        // link's does.
                        CivicUnderlined(
                          style: names.copyWith(
                            color: ink,
                            decoration: TextDecoration.underline,
                            decorationColor: Color.lerp(
                              t.action,
                              t.onFocus.withValues(alpha: 0),
                              focus,
                            ),
                          ),
                          child: Text(
                            column.label,
                            textAlign: column.numeric ? TextAlign.end : null,
                          ),
                        ),
                        CivicGlyph(
                          switch (sort) {
                            RawSortDirection.ascending =>
                              RawGlyph.sortAscending,
                            RawSortDirection.descending =>
                              RawGlyph.sortDescending,
                            null => RawGlyph.sortable,
                          },
                          size: glyph,
                          applyTextScaling: true,
                          color: ink,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        cellBuilder: cellBuilder,
        rowBuilder: (context, row, cells) {
          final focused = row.states.contains(WidgetState.focused);
          final hovered = row.states.contains(WidgetState.hovered);
          final so = RawStyleOf(
            [style, t.tableStyle],
            {...row.states, if (row.selected) WidgetState.selected},
          );
          final words = so.foregroundColor ?? t.textPrimary;
          // Held, the row greys a step deeper than under a pointer, as a
          // list row: a finger draws no hover.
          final rest =
              so.backgroundColor ??
              (row.states.contains(WidgetState.pressed)
                  ? Color.lerp(t.surface, civicRowWash(t), 0.6)!
                  : row.selected || hovered
                  ? t.surface
                  : t.surface.withValues(alpha: 0));
          return CivicSpringValue(
            value: focused ? 1 : 0,
            role: CivicMotionRole.focus,
            effects: true,
            builder: (context, focus, _) {
              // The words turn to ink as the plate comes up.
              final ink = Color.lerp(words, t.onFocus, focus)!;
              return civicCast(
                so.shadows,
                const RoundedRectangleBorder(),
                CustomPaint(
                  // The plate grows past the row's ends as it comes up, so its
                  // words stand inset on it; the focus bar comes up under it
                  // as the hairline goes.
                  painter: CivicSurfacePainter(
                    fill: rest,
                    edgeColor: t.onFocus,
                    edgeHeight: 0,
                    press: 0,
                    focus: focus,
                    focusColor: t.focus,
                    barColor: t.focusBar,
                    outset: CivicSpacing.s8 * focus,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Color.lerp(
                            so.sideColor ?? so.side?.color ?? t.rule,
                            (so.sideColor ?? so.side?.color ?? t.rule)
                                .withValues(alpha: 0),
                            row.isExpanded ? 1 : focus,
                          )!,
                          width: so.side?.width ?? 1,
                        ),
                      ),
                    ),
                    child: DefaultTextStyle.merge(
                      style: text.body.copyWith(color: ink),
                      child: IconTheme.merge(
                        data: IconThemeData(color: ink),
                        child: stacked
                            ? block(row, cells, ink, focus)
                            : Row(
                                children: [
                                  if (openWidth > 0) opener(row, ink),
                                  if (selectable) tick(row.selected, ink),
                                  for (final (i, c) in cells.indexed)
                                    cell(i, c),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
      if (!constraints.hasBoundedWidth) {
        return SizedBox(width: width, child: table);
      }
      return table;
    }

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (heading != null) ...[
            Semantics(header: true, child: civicText(heading, text.headingM)),
            const SizedBox(height: CivicSpacing.s16),
          ],
          civicSized(own, LayoutBuilder(builder: table)),
          if (controller.pageCount > 1) ...[
            const SizedBox(height: CivicSpacing.s24),
            CivicPagination(
              pageCount: controller.pageCount,
              selectedIndex: controller.page,
              onPageChanged: controller.goToPage,
            ),
          ],
        ],
      ),
    );
  }

  static double _columnWidth(
    BuildContext context,
    RawDataColumn<dynamic> column,
    TextStyle style,
    TextScaler scaler,
  ) {
    final word = _longestWord(context, column.label, style, scaler);
    final icon = column.sortable ? scaler.scale(_glyph) : 0.0;
    return math.max(word, icon) + CivicSpacing.s16;
  }

  /// The width of the longest word in the cells of [column], for cells that are
  /// a [Text]; 0 when there are none.
  double _cellsWidth(
    BuildContext context,
    List<R> rows,
    RawDataColumn<R> column,
    TextStyle style,
    TextScaler scaler,
  ) {
    var widest = 0.0;
    for (final row in rows) {
      final cell = cellBuilder(context, row, column);
      if (cell is! Text) continue;
      final words = cell.data ?? cell.textSpan?.toPlainText();
      if (words == null || words.isEmpty) continue;
      widest = math.max(
        widest,
        _longestWord(context, words, style.merge(cell.style), scaler),
      );
    }
    return widest == 0 ? 0 : widest + CivicSpacing.s16;
  }

  static double _longestWord(
    BuildContext context,
    String words,
    TextStyle style,
    TextScaler scaler,
  ) {
    final p = TextPainter(
      text: TextSpan(text: words, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final word = p.minIntrinsicWidth.ceilToDouble();
    p.dispose();
    return word;
  }

  /// The size of the box that shows whether a row is selected.
  static const double _tick = 24;

  /// The size of the icons.
  static const double _glyph = 18;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('caption', caption, defaultValue: null))
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate))
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
