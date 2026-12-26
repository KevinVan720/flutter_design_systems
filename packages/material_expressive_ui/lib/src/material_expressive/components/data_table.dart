/// The data table, painted on ui_core's `RawDataTable`: sortable
/// headers, selectable rows, a page at a time.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../parts/state_container.dart';
import '../parts/part_style.dart';
import '../parts/corners.dart';
import '../component_themes.dart';
import '../internal/tokens/list_tokens.g.dart';
import '../motion.dart';
import '../parts/change.dart';
import '../parts/expand_glyph.dart';
import '../spacing.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import '../internal/tokens/assist_chip_tokens.g.dart';
import 'lists.dart' show ExpressiveDivider;
import 'selection.dart' show ExpressiveCheckbox;
import 'wayfinding.dart' show ExpressivePagination;

import '../glyphs.dart';

// The table's state, so a screen builds an ExpressiveDataTable through the
// barrel alone.
export 'package:ui_core/ui_core.dart'
    show
        RawDataTableSelection,
        RawSortDirection,
        RawDataColumn,
        RawDataTableController,
        RawDataRowDetails;

/// A sorted header's arrow: Material's small icon (a chip's 18dp).
const double _arrow = ExpressiveAssistChipTokens.iconSize;

// Large text, or a very narrow phone: words need room more than numbers do.
bool _isTight(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.5 ||
    MediaQuery.sizeOf(context).width < 360;

/// The rows a [RawDataTableController] holds, a page at a time, under a
/// header that sorts (shadcn's `DataTable`; Material's data table): rows
/// in the list item's grammar, as [ExpressiveTable]'s, at least 56dp tall,
/// a hairline between each, a chosen row on the list's selected container
/// (`secondaryContainer`), the state layer filling the row's own square,
/// the focus ring inside it. With [selectable] a checkbox stands before
/// each row and a tristate one before the header, which takes the page.
/// A sortable header is a pill: its label and an arrow pointing the sort's
/// way, its state layer on the pill, its target the minimum touch target tall. Past one page,
/// [ExpressivePagination] stands under the rows.
///
/// The keys are ui_core's: one tab stop for the rows, Up and Down between
/// them, Home and End, Space or a press selects, Shift with either a run,
/// Ctrl or Cmd with A the page, Enter runs [onActivate]. Give it a bounded
/// width: the columns share it ([columnFlex]).
///
/// With [detailBuilder] a row has something inside: a chevron at its start, or
/// the right and left arrow keys, open it under the row.
///
/// ```dart
/// ExpressiveDataTable<String>(controller: orders, cellBuilder: (context, order, column) => Text(order))
/// ```
class ExpressiveDataTable<R> extends StatelessWidget {
  /// A table of [controller]'s rows.
  const ExpressiveDataTable({
    required this.controller,
    required this.cellBuilder,
    this.detailBuilder,
    this.selectable = true,
    this.onActivate,
    this.columnFlex = const <String, int>{},
    this.style,
    super.key,
  });

  /// Stateful visual overrides before the data table theme: the header's
  /// text (textStyle, foregroundColor; a sorted column resolves in the
  /// selected state) and the rows' background, foreground and outline (a chosen row
  /// resolves selected).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `shape`, `corners`,
  /// `padding`, `textStyle` and `borderRadius`. `minimumSize`, `maximumSize`
  /// and `fixedSize` don't apply: the table takes its parent's width and its
  /// lines' height.
  final ExpressiveComponentThemeData? style;

  /// The rows, columns, sort, filter, selection and page.
  final RawDataTableController<R> controller;

  /// A cell: usually a `Text`, which takes the row's type and colour.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// What is inside a row; null for a row with nothing inside. A chevron at the
  /// row's start, or the right and left arrow keys, open it below the row, over
  /// the table's whole width. Sorting and turning the page keep what is open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Whether rows are chosen, each with its checkbox.
  final bool selectable;

  /// A row's Enter, or its press when rows are not chosen.
  final ValueChanged<R>? onActivate;

  /// Each column's share of the width by its id; 1 when absent.
  final Map<String, int> columnFlex;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final t = context.expressiveTheme;
        final strings = ExpressiveLocalizations.of(context);
        final pages = controller.pageCount;
        final empty = controller.pageRows.isEmpty;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            RawDataTable<R>(
              controller: controller,
              selectable: selectable,
              onActivate: onActivate,
              detailBuilder: detailBuilder,
              detailRowBuilder: _detail,
              motion: expressiveMotionOf(
                context,
                ExpressiveMotionKey.defaultSpatial,
              ),
              headerRowBuilder: (context, cells) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _line(
                    context,
                    lead: selectable
                        ? ExpressiveCheckbox(
                            value: switch (controller.pageSelection) {
                              RawDataTableSelection.none => false,
                              RawDataTableSelection.some => null,
                              RawDataTableSelection.all => true,
                            },
                            tristate: true,
                            semanticLabel: strings.selectPage,
                            onChanged: !empty
                                ? (_) => controller.togglePage()
                                : null,
                          )
                        : null,
                    cells: cells,
                  ),
                  const ExpressiveDivider(),
                ],
              ),
              headerBuilder: _header,
              cellBuilder: (context, row, column) {
                final cell = cellBuilder(context, row, column);
                return Align(
                  alignment: column.numeric
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  // A number is never cut: in large text it gives way a little.
                  child: column.numeric && _isTight(context)
                      ? FittedBox(fit: BoxFit.scaleDown, child: cell)
                      : cell,
                );
              },
              rowBuilder: (context, row, cells) => _row(context, row, cells),
            ),
            if (empty)
              SizedBox(
                height: ExpressiveListTokens.itemOneLineContainerHeight,
                child: Center(
                  child: Text(
                    strings.noResults,
                    style: t.type.bodyMedium.copyWith(
                      color: t.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            if (pages > 1)
              Padding(
                padding: const EdgeInsets.only(top: ExpressiveSpacing.s8),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: ExpressivePagination(
                    page: controller.page + 1,
                    pageCount: pages,
                    onChanged: (page) => controller.goToPage(page - 1),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// One line of the table: what opens it, the checkbox, then the cells in
  /// their shares, inset as a list item.
  Widget _line(
    BuildContext context, {
    required Widget? lead,
    required List<Widget> cells,
    Widget? opener,
  }) {
    final columns = controller.columns;
    final t = context.expressiveTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: ExpressiveListTokens.itemOneLineContainerHeight,
      ),
      child: Padding(
        // A style's padding: the room at a line's ends.
        padding:
            ExpressivePartStyle(t.dataTableTheme, style).padding ??
            EdgeInsetsDirectional.only(
              start: lead == null && detailBuilder == null
                  ? ExpressiveListTokens.itemLeadingSpace
                  : ExpressiveSpacing.s4,
              end: ExpressiveListTokens.itemTrailingSpace,
            ),
        child: Row(
          children: <Widget>[
            if (detailBuilder != null) ...<Widget>[
              SizedBox(width: ExpressiveSpacing.s48, child: opener),
              if (lead == null) const SizedBox(width: ExpressiveSpacing.s4),
            ],
            if (lead != null) ...<Widget>[
              SizedBox(
                width: ExpressiveSpacing.s48,
                child: Center(child: lead),
              ),
              const SizedBox(width: ExpressiveSpacing.s4),
            ],
            for (var i = 0; i < cells.length; i++) ...<Widget>[
              if (i > 0)
                const SizedBox(width: ExpressiveListTokens.itemBetweenSpace),
              Expanded(
                flex: i < columns.length ? _share(context, columns[i]) : 1,
                child: cells[i],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // A column's share of the line. Where it is tight words get half as much
  // again as numbers, for the longest of them to stay whole on a phone.
  int _share(BuildContext context, RawDataColumn<R> column) =>
      (columnFlex[column.id] ?? 1) *
      (!_isTight(context)
          ? 1
          : column.numeric
          ? 2
          : 3);

  Widget _header(
    BuildContext context,
    RawDataColumn<R> column,
    RawSortDirection? sort,
    Set<WidgetState> states,
  ) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final own = ExpressivePartStyle(t.dataTableTheme, style, <WidgetState>{
      ...states,
      if (sort != null) WidgetState.selected,
    });
    final words = own.text(
      t.type.labelLarge,
      color: sort == null ? c.onSurfaceVariant : c.onSurface,
    );
    final ink = words.color ?? c.onSurface;
    final label = Text(
      column.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: words,
    );
    final align = column.numeric
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;
    if (!column.sortable) return Align(alignment: align, child: label);
    // The pill's padding stands outside the column's edge, so the label
    // lines up with the cells under it.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final shift = (column.numeric ? 1 : -1) * (rtl ? -1 : 1) * 8.0;
    // The pill keeps its 32dp; the header's target is the minimum touch target tall.
    return ExpressiveMinimumInteractiveSize(
      child: Align(
        alignment: align,
        child: Transform.translate(
          offset: Offset(shift, 0),
          child: ExpressiveStateContainer(
            states: states,
            shape: t.shapes.full,
            color: expressiveTransparent,
            contentColor: ink,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: ExpressiveSpacing.s8,
              vertical: ExpressiveSpacing.s6,
            ),
            // A numeric column's arrow stands before its label (as
            // Flutter's DataTable puts it), so the label ends where the
            // numbers under it do.
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (!column.numeric) Flexible(child: label),
                if (!column.numeric)
                  const SizedBox(width: ExpressiveSpacing.s4),
                // The arrow's place is kept free where there is room for it.
                SizedBox(
                  width: sort == null && _isTight(context) ? 0 : _arrow,
                  height: _arrow,
                  child: sort == null
                      ? null
                      : ExpressiveGlyph(
                          sort == RawSortDirection.ascending
                              ? RawGlyph.sortAscending
                              : RawGlyph.sortDescending,
                          size: _arrow,
                          color: ink,
                        ),
                ),
                if (column.numeric) const SizedBox(width: ExpressiveSpacing.s4),
                if (column.numeric) Flexible(child: label),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // What is inside a row, on a container of its own, from where the first
  // column's words start.
  Widget _detail(
    BuildContext context,
    RawDataRowDetails<R> row,
    Widget detail,
    Animation<double> animation,
  ) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final lead =
        ExpressiveSpacing.s56 + (selectable ? ExpressiveSpacing.s48 : 0);
    return SizeTransition(
      sizeFactor: animation,
      alignment: Alignment.topCenter,
      child: LayoutBuilder(
        builder: (context, box) => Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: ExpressiveSpacing.s8),
          padding: EdgeInsetsDirectional.fromSTEB(
            // On a phone the words need the room.
            box.maxWidth < 480 ? ExpressiveSpacing.s16 : lead,
            ExpressiveSpacing.s16,
            ExpressiveSpacing.s16,
            ExpressiveSpacing.s16,
          ),
          decoration: ShapeDecoration(
            color: c.surfaceContainer,
            shape: t.shapes.large,
          ),
          child: DefaultTextStyle.merge(
            style: t.type.bodyMedium.copyWith(color: c.onSurface),
            child: detail,
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    RawDataRowDetails<R> row,
    List<Widget> cells,
  ) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final strings = ExpressiveLocalizations.of(context);
    final own = ExpressivePartStyle(t.dataTableTheme, style, <WidgetState>{
      ...row.states,
      if (row.selected) WidgetState.selected,
    });
    final words = own.text(
      t.type.of(ExpressiveListTokens.itemLabelTextFont),
      color: c.role(
        row.selected
            ? ExpressiveListTokens.itemSelectedLabelTextColor
            : ExpressiveListTokens.itemLabelTextColor,
      ),
    );
    final content = words.color!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (row.index > 0) const ExpressiveDivider(),
        ExpressiveStateContainer(
          states: row.states,
          shape: expressiveOutline(
            t,
            own.layered,
            own.states,
            t.shapes.of(ExpressiveListTokens.itemContainerShape),
          ),
          color:
              own.background ??
              (row.selected
                  ? c.role(ExpressiveListTokens.itemSelectedContainerColor)
                  : expressiveTransparent),
          contentColor: content,
          focusInward: true,
          child: DefaultTextStyle.merge(
            style: words,
            maxLines: _isTight(context) ? 3 : 1,
            overflow: TextOverflow.ellipsis,
            child: _line(
              context,
              lead: selectable
                  ? ExcludeFocus(
                      child: ExpressiveCheckbox(
                        value: row.selected,
                        semanticLabel: strings.selectRow,
                        onChanged: (_) => row.toggle(),
                      ),
                    )
                  : null,
              opener: switch (row.toggleExpanded) {
                null => null,
                final toggle => _Opener(
                  expanded: row.isExpanded,
                  onTap: toggle,
                ),
              },
              cells: cells,
            ),
          ),
        ),
      ],
    );
  }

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
      ..add(
        DiagnosticsProperty<bool>('selectable', selectable, defaultValue: true),
      )
      ..add(ObjectFlagProperty<ValueChanged<R>?>.has('onActivate', onActivate))
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<String, int>>(
          'columnFlex',
          columnFlex,
          defaultValue: const <String, int>{},
        ),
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

// The chevron at a row's start, which turns as the row opens. The row itself
// says whether it is open, and opens by the arrow keys.
class _Opener extends StatelessWidget {
  const _Opener({required this.expanded, required this.onTap});

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: ExpressiveListTokens.itemOneLineContainerHeight,
          child: Center(child: ExpressiveExpandGlyph(expanded: expanded)),
        ),
      ),
    ),
  );
}
