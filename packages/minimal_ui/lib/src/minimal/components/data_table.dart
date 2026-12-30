/// A data table that sorts, filters, selects and pages its rows itself.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/column_plan.dart';
import '../helpers/controls.dart';
import '../helpers/edge_fade.dart';
import '../helpers/field.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'pressable.dart';
import 'status.dart';

const double _header = 30;
const double _row = 40;
const double _box = 16;
const double _check = 40;
const double _chevron = 32;

/// The size of the sort arrow, and the gap before it.
const double _sortGlyph = 12;
const double _sortGap = 2;

/// A column of a [MinimalDataTable].
///
/// ```dart
/// MinimalDataColumn<({String name, double total})>('Total', value: (o) => '\$${o.total}', sortKey: (o) => o.total, numeric: true)
/// ```
@immutable
class MinimalDataColumn<R> {
  /// A column labelled [label].
  const MinimalDataColumn(
    this.label, {
    required this.value,
    this.sortKey,
    this.sortable = false,
    this.numeric = false,
    this.mono = false,
    this.flex = 1,
    this.cellBuilder,
  });

  /// Its label, shown in capitals.
  final String label;

  /// The text of a row in this column.
  final String Function(R row) value;

  /// What the rows are sorted by; null sorts by the text.
  final Comparable<Object?> Function(R row)? sortKey;

  /// Whether pressing its label sorts the rows. With a [sortKey] it always
  /// does.
  final bool sortable;

  /// Whether it holds numbers: in Geist Mono, at the end, and never cut.
  final bool numeric;

  /// Whether it holds ids or codes: in Geist Mono and never cut.
  final bool mono;

  /// Its share of the width that is left over. A [numeric] or [mono] column is
  /// as wide as its content instead.
  final int flex;

  /// Builds a cell in place of the text, such as a status badge. The width of
  /// the column still comes from the text of [value].
  final Widget Function(BuildContext context, R row)? cellBuilder;
}

/// A table that sorts, filters, selects and pages its rows itself. When your
/// app or a server does that, use a [MinimalTable].
///
/// It is one Tab stop: Up and Down move between the rows, Space selects one,
/// Enter calls [onRowActivated]. When the columns don't fit, the table scrolls
/// sideways.
///
/// ```dart
/// MinimalDataTable<({String name, double total})>(rows: orders, columns: [MinimalDataColumn('Customer', value: (o) => o.name, sortable: true), MinimalDataColumn('Total', value: (o) => '\$${o.total}', sortKey: (o) => o.total, numeric: true)], pageSize: 10, onSelectionChanged: setChosen)
/// ```
class MinimalDataTable<R> extends StatefulWidget {
  /// A table of [rows] with [columns].
  const MinimalDataTable({
    super.key,
    required this.rows,
    required this.columns,
    this.rowKey,
    this.pageSize,
    this.query = '',
    this.filter,
    this.selectable = true,
    this.onSelectionChanged,
    this.onRowActivated,
    this.detailBuilder,
    this.style,
  });

  /// All rows, in the order they have when nothing is sorted.
  final List<R> rows;

  /// The columns.
  final List<MinimalDataColumn<R>> columns;

  /// What tells the rows apart when [rows] changes, such as an id; null uses
  /// the row itself.
  final Object Function(R row)? rowKey;

  /// How many rows a page has; null shows all rows.
  final int? pageSize;

  /// The text the rows are filtered by; empty shows all rows.
  final String query;

  /// Whether a row matches [query]; null looks for it in the text of every
  /// column.
  final bool Function(R row, String query)? filter;

  /// Whether rows can be selected.
  final bool selectable;

  /// Called with the selected rows when they change, also because one of them
  /// is no longer in [rows].
  final ValueChanged<List<R>>? onSelectionChanged;

  /// Called with the row on Enter, or on a press when it isn't [selectable].
  final ValueChanged<R>? onRowActivated;

  /// Builds what opens below a row with the arrow at its start; return null for
  /// a row that doesn't open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Its style, over [MinimalComponentThemes.table], as [MinimalTable.style].
  ///
  /// Doesn't use `depth`, `shadows`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  State<MinimalDataTable<R>> createState() => _MinimalDataTableState<R>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<R>('rows', rows))
      ..add(IterableProperty<MinimalDataColumn<R>>('columns', columns))
      ..add(ObjectFlagProperty<Object Function(R row)>.has('rowKey', rowKey))
      ..add(IntProperty('pageSize', pageSize, defaultValue: null))
      ..add(StringProperty('query', query, defaultValue: ''))
      ..add(
        ObjectFlagProperty<bool Function(R row, String query)>.has(
          'filter',
          filter,
        ),
      )
      ..add(
        FlagProperty(
          'selectable',
          value: selectable,
          ifFalse: 'selectable: false',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<List<R>>>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<R>>.has(
          'onRowActivated',
          onRowActivated,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalDataTableState<R> extends State<MinimalDataTable<R>> {
  late RawDataTableController<R> _table = _make();
  int _selected = 0;

  RawDataTableController<R> _make() =>
      RawDataTableController<R>(
          rows: widget.rows,
          rowKey: widget.rowKey,
          pageSize: widget.pageSize,
          columns: [
            for (final (i, c) in widget.columns.indexed)
              RawDataColumn<R>(
                id: '$i',
                label: c.label,
                numeric: c.numeric,
                sortKey:
                    c.sortKey ??
                    (c.sortable ? (R row) => c.value(row).toLowerCase() : null),
              ),
          ],
          filter:
              widget.filter ??
              (row, query) {
                final q = query.toLowerCase();
                return widget.columns.any(
                  (c) => c.value(row).toLowerCase().contains(q),
                );
              },
        )
        ..query = widget.query
        ..addListener(_changed);

  // Whether the table is being given other rows or columns, while the app builds.
  bool _updating = false;

  void _changed() {
    if (_updating) return;
    _tell();
    setState(() {});
  }

  // Tells the app which rows are selected. A press selects rows or deselects
  // some, never both, so their number says whether they are others.
  void _tell() {
    final count = _table.selectedCount;
    if (count == _selected) return;
    _selected = count;
    widget.onSelectionChanged?.call(_table.selectedRows);
  }

  @override
  void didUpdateWidget(MinimalDataTable<R> old) {
    super.didUpdateWidget(old);
    _updating = true;
    if (old.columns.length != widget.columns.length) {
      final key = widget.rowKey ?? (R row) => row as Object;
      final selected = {for (final row in _table.selectedRows) key(row)};
      _table.dispose();
      _table = _make();
      for (final row in widget.rows) {
        if (selected.contains(key(row))) _table.toggle(row);
      }
    } else {
      if (!identical(old.rows, widget.rows)) _table.rows = widget.rows;
      if (old.pageSize != widget.pageSize) _table.pageSize = widget.pageSize;
      _table.query = widget.query;
    }
    _updating = false;
    if (_table.selectedCount != _selected) {
      // The app is building, and may not be asked to build again before that is
      // done.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tell();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The theme says so when a font has arrived, which no part of the key shows.
    _measuredFor = null;
  }

  @override
  void dispose() {
    _table.dispose();
    super.dispose();
  }

  /// What the columns need, and what that was measured for.
  List<MinimalPlanColumn>? _plan;
  Object? _measuredFor;

  /// What each column needs, measured over all rows, so that the widths are the
  /// same on every page.
  List<MinimalPlanColumn> _measure(
    BuildContext context,
    TextStyle headerType,
    RawStyleOf so,
  ) {
    final t = context.minimalTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    // The rows' count with the list: a list grown in place still measures
    // its new rows.
    final key = (
      widget.rows,
      widget.rows.length,
      widget.columns,
      t,
      scaler,
      direction,
      so.textStyle,
      so.iconSize,
    );
    final cached = _plan;
    if (cached != null && _measuredFor == key) return cached;
    double measure(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width.ceilToDouble();
    }

    double widest(MinimalDataColumn<R> c, double Function(String) of) => [
      measure(
            upperCaseFor(c.label, Localizations.maybeLocaleOf(context)),
            headerType,
          ) +
          (c.sortKey != null || c.sortable
              ? _sortGap + (so.iconSize ?? _sortGlyph)
              : 0),
      for (final row in widget.rows) of(c.value(row)),
    ].reduce(math.max);
    double badge(String label) =>
        measure(label, MinimalStatusBadge.labelStyleOf(t)) +
        MinimalStatusBadge.padding.horizontal +
        MinimalStatusBadge.dotSize +
        MinimalStatusBadge.dotGap +
        2 * t.hairline;

    // The least a column of words is cut to grows with the words.
    final cut = scaler.scale(MinimalColumnMetrics.minShared);

    MinimalPlanColumn plan(MinimalDataColumn<R> c) {
      if (c.cellBuilder != null) {
        final badges = [
          0.0,
          for (final row in widget.rows) badge(c.value(row)),
        ].reduce(math.max);
        final header = widest(c, (_) => 0.0);
        return MinimalPlanColumn.shared(
          flex: c.flex,
          want: math.max(header, badges),
          least: math.max(badges, math.min(header, cut)),
        );
      }
      if (c.numeric || c.mono) {
        return MinimalPlanColumn.fixed(
          widest(c, (v) => measure(v, so.text(t.monoValue, t.foreground))),
          figures: true,
        );
      }
      final words = widest(
        c,
        (v) => measure(v, so.text(t.bodySmall, t.foreground)),
      );
      return MinimalPlanColumn.shared(
        flex: c.flex,
        want: words,
        least: math.min(words, cut),
      );
    }

    final columns = [for (final c in widget.columns) plan(c)];
    _plan = columns;
    _measuredFor = key;
    return columns;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    // The table's header type (MinimalTable): the label at 11 px.
    final headerType = t.label.copyWith(fontSize: 11);
    final styles = [widget.style, t.components.table];
    final so = RawStyleOf(styles, const {});
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final room = so.paddingIn(context);
    final inset = room == null
        ? MinimalChromeMetrics.gutter
        : (rtl ? room.right : room.left);
    final inEnd = room == null
        ? MinimalChromeMetrics.gutter
        : (rtl ? room.left : room.right);
    final rule = so.rule(t.rule);
    final byId = {for (final (i, c) in widget.columns.indexed) '$i': c};
    final plan = _measure(context, headerType, so);
    // The check column: a finger wide at a finger, so the boxes' target
    // (the header's select-all) stands whole.
    final check = math.max(_check, minimalTapTargetHeight(context));
    // The chevrons' column, before the check boxes: a finger wide at a finger.
    final chevrons = widget.detailBuilder == null
        ? 0.0
        : math.max(_chevron, minimalTapTargetHeight(context));
    final lead = chevrons + (widget.selectable ? check : inset);
    // The air after the last column: the gutter, or, past a check column,
    // the air before its boxes, so the two sides match.
    final trail = widget.selectable ? (check - _box) / 2 : inEnd;
    // The width it scrolls at: the least that cuts nothing that must stay
    // whole.
    final need = lead + trail + minimalLeastExtent(plan);
    // The width it scrolls at: every word whole, since it scrolls anyway.
    final whole = math.max(need, lead + trail + minimalWholeExtent(plan));
    // The last shared column takes what rounding leaves; with none, the
    // last column takes the slack, so the figures still end at the table's
    // end.
    final shared = plan.lastIndexWhere((c) => c.shared);
    final fill = shared >= 0 ? shared : plan.length - 1;
    // On a sideways table's ground (it scrolls) the ground draws the band,
    // a picked row's wash and the rules across the frame; a row keeps the
    // rule's room, unpainted.
    final clear = rule.copyWith(color: const Color(0x00000000));

    Widget box(bool? on, Set<WidgetState> states) {
      final shape = t.shapes.mark;
      final filled = on != false;
      return Container(
        width: _box,
        height: _box,
        decoration: minimalFrame(
          shape,
          fill: filled ? t.primary : t.card,
          side: minimalLineSide(filled ? t.primary : t.input, t.borderWidth),
        ),
        foregroundDecoration: minimalStateLayer(
          t,
          shape,
          states,
          gapColor: minimalBackgroundColor(context),
        ),
        child: on == false
            ? null
            : MinimalGlyph(
                on == true ? RawGlyph.check : RawGlyph.indeterminate,
                size: MinimalIconSize.i14,
                color: t.primaryForeground,
              ),
      );
    }

    Widget cells(MinimalColumnPlan layout, List<Widget> cells) => Row(
      children: [
        for (final (i, cell) in cells.indexed) ...[
          if (i > 0) SizedBox(width: layout.gapBefore(i)),
          if (i == fill)
            Expanded(child: cell)
          else
            SizedBox(width: layout.widths[i], child: cell),
        ],
      ],
    );

    // A row that selects or opens, and a band whose headers sort, stand at
    // least the tap floor (40 at a finger); a pointer keeps the compact
    // 40 and 30.
    final rowFloor =
        widget.selectable ||
            widget.onRowActivated != null ||
            widget.detailBuilder != null
        ? minimalTapTargetHeight(context)
        : 0.0;
    final headerFloor =
        widget.selectable || widget.columns.any((c) => c.sortable)
        ? minimalTapTargetHeight(context)
        : 0.0;

    Widget tableAt(MinimalColumnPlan layout, {double? view}) => RawDataTable<R>(
      // The arrow, as over every Minimal control but a link.
      mouseCursor: SystemMouseCursors.basic,
      controller: _table,
      selectable: widget.selectable,
      onActivate: widget.onRowActivated,
      detailBuilder: widget.detailBuilder,
      viewportWidth: view,
      motion: RawMotion.timed(duration: t.motion.slow, curve: t.motion.curve),
      // What is inside stands on the sunken fill, its start on the first
      // column's, over the rule that ends the row.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: Container(
          width: double.infinity,
          padding: EdgeInsetsDirectional.fromSTEB(
            view == null ? lead : inset,
            MinimalSpacing.s12,
            math.max(trail, MinimalSpacing.s12),
            MinimalSpacing.s12,
          ),
          decoration: BoxDecoration(
            color: t.sunken,
            border: Border(bottom: rule),
          ),
          child: MinimalBackgroundFill(
            fill: t.sunken,
            child: DefaultTextStyle.merge(
              style: t.bodySmall.c(t.foreground),
              child: detail,
            ),
          ),
        ),
      ),
      sortedHint: (d) => d == RawSortDirection.ascending
          ? words.sortedAscending
          : words.sortedDescending,
      headerBuilder: (context, column, sort, states) {
        final c = byId[column.id]!;
        const shape = RoundedRectangleBorder();
        return Container(
          height: math.max(_header, headerFloor + t.rule.width),
          alignment: c.numeric
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          foregroundDecoration: minimalStateLayer(
            t,
            shape,
            states,
            inside: true,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  upperCaseFor(c.label, Localizations.maybeLocaleOf(context)),
                  semanticsLabel: c.label,
                  style: headerType.c(
                    sort == null ? t.mutedForeground : t.foreground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (sort != null) ...[
                const SizedBox.square(dimension: 2),
                MinimalGlyph(
                  sort == RawSortDirection.ascending
                      ? RawGlyph.sortAscending
                      : RawGlyph.sortDescending,
                  size: so.iconSize ?? 12,
                  color: t.foreground,
                ),
              ],
            ],
          ),
        );
      },
      headerRowBuilder: (context, header) {
        final grounded = MinimalTableBackground.of(context);
        final band = Container(
          height: math.max(_header, headerFloor + t.rule.width),
          padding: EdgeInsetsDirectional.only(end: trail),
          decoration: BoxDecoration(
            color: grounded ? null : t.muted,
            border: Border(bottom: grounded ? clear : rule),
          ),
          child: Row(
            children: [
              if (chevrons > 0) SizedBox(width: chevrons),
              if (widget.selectable)
                SizedBox(
                  width: check,
                  child: Center(
                    child: MinimalPressable(
                      onPressed: _table.togglePage,
                      checked:
                          _table.pageSelection == RawDataTableSelection.all,
                      semanticLabel: words.selectAllRows,
                      shape: t.shapes.mark,
                      builder: (context, states) =>
                          box(switch (_table.pageSelection) {
                            RawDataTableSelection.none => false,
                            RawDataTableSelection.some => null,
                            RawDataTableSelection.all => true,
                          }, const {}),
                    ),
                  ),
                )
              else
                SizedBox.square(dimension: inset),
              Expanded(child: cells(layout, header)),
            ],
          ),
        );
        if (!grounded) return band;
        return MinimalTableBackgroundRow(
          header: true,
          fill: t.muted,
          bottom: rule,
          child: band,
        );
      },
      cellBuilder: (context, row, column) {
        final c = byId[column.id]!;
        final custom = c.cellBuilder;
        if (custom != null) return custom(context, row);
        // The words by their capitals, on the row's middle.
        return minimalCapLabel(
          Text(
            c.value(row),
            textAlign: c.numeric ? TextAlign.end : TextAlign.start,
            style: so.text(
              c.numeric || c.mono ? t.monoValue : t.bodySmall,
              so.foregroundColor ?? t.foreground,
            ),
            // Large text has a second line; a number stays on one.
            maxLines:
                !c.numeric && MediaQuery.textScalerOf(context).scale(1) > 1.5
                ? 2
                : 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
      rowBuilder: (context, row, cellsOf) {
        final at = RawStyleOf(styles, row.states);
        final shape = at.outlineOr(
          t,
          RawCorner.none,
          const RoundedRectangleBorder(),
        );
        final fill = at.backgroundColor ?? (row.selected ? t.selection : null);
        final foot = at.rule(t.rule);
        final grounded = MinimalTableBackground.of(context);
        Widget line = Container(
          constraints: at.boxConstraints(
            BoxConstraints(minHeight: math.max(_row, rowFloor)),
          ),
          padding: EdgeInsetsDirectional.only(end: trail),
          decoration: !at.shaped
              ? BoxDecoration(
                  color: grounded ? null : fill,
                  border: Border(bottom: grounded ? clear : foot),
                )
              : minimalFrame(shape, fill: grounded ? null : fill),
          foregroundDecoration: minimalStateLayer(
            t,
            shape,
            row.states,
            inside: true,
          ),
          child: Row(
            children: [
              if (chevrons > 0)
                SizedBox(
                  width: chevrons,
                  child: switch (row.toggleExpanded) {
                    null => null,
                    final toggle => _RowChevron(
                      isOpen: row.isExpanded,
                      height: math.max(_row, rowFloor) - foot.width,
                      onTap: toggle,
                    ),
                  },
                ),
              if (widget.selectable)
                SizedBox(
                  width: check,
                  child: Center(
                    // The row's own press toggles it; the box only shows it.
                    child: ExcludeSemantics(child: box(row.selected, const {})),
                  ),
                )
              else
                SizedBox.square(dimension: inset),
              Expanded(child: cells(layout, cellsOf)),
            ],
          ),
        );
        // A shaped row's rule runs under its face.
        if (at.shaped) {
          line = DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: grounded ? clear : foot),
            ),
            child: line,
          );
        }
        if (!grounded) return line;
        return MinimalTableBackgroundRow(fill: fill, bottom: foot, child: line);
      },
    );

    final size = _table.pageSize;
    final count = _table.filteredRows.length;
    Widget? pager;
    if (size != null && count > size) {
      final first = _table.page * size + 1;
      final last = (first + size - 1).clamp(1, count);
      pager = Padding(
        // The count starts on the table's leading edge: the check boxes'
        // where they lead the rows, else the cells'.
        padding: EdgeInsetsDirectional.only(
          start: widget.selectable ? chevrons + (check - _box) / 2 : lead,
          end: trail - MinimalSpacing.s8,
          top: MinimalSpacing.s4,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                words.rowsOf(first, last, count),
                style: t.monoValue.c(t.mutedForeground),
              ),
            ),
            MinimalIconButton(
              const MinimalGlyph(RawGlyph.chevronStart),
              semanticLabel: words.previousPage,
              size: MinimalButtonSize.small,
              onPressed: _table.page > 0
                  ? () => _table.goToPage(_table.page - 1)
                  : null,
            ),
            const SizedBox.square(dimension: MinimalSpacing.s8),
            MinimalIconButton(
              const MinimalGlyph(RawGlyph.chevronEnd),
              semanticLabel: words.nextPage,
              size: MinimalButtonSize.small,
              onPressed: _table.page < _table.pageCount - 1
                  ? () => _table.goToPage(_table.page + 1)
                  : null,
            ),
          ],
        ),
      );
    }

    // The columns share the width there is. Too narrow for every column at
    // its least, the table scrolls sideways as one piece, its header with
    // it, its words fading where it is cut while its band and rules run on
    // to the edge; the pager stays put under it.
    final fitted = LayoutBuilder(
      builder: (context, box) {
        final scrolls = box.hasBoundedWidth && box.maxWidth < need;
        final width = box.hasBoundedWidth && !scrolls ? box.maxWidth : whole;
        final table = tableAt(
          minimalPlanColumns(plan, width - lead - trail),
          view: scrolls ? box.maxWidth : null,
        );
        if (!scrolls) {
          return box.hasBoundedWidth
              ? table
              : SizedBox(width: width, child: table);
        }
        return MinimalTableBackground(
          child: MinimalEdgeFade(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: whole, child: table),
            ),
          ),
        );
      },
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        fitted,
        // The empty line starts on the first column's keyline, its
        // heading's, past the check column where there is one.
        if (count == 0)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: lead,
              end: trail,
              top: MinimalSpacing.s16,
              bottom: MinimalSpacing.s16,
            ),
            child: Text(words.noRows, style: t.bodySmall.c(t.mutedForeground)),
          ),
        ?pager,
      ],
    );
  }
}

// The chevron at a row's start, which turns down as the row opens. The row
// itself says whether it is open, and opens by the arrow keys.
class _RowChevron extends StatefulWidget {
  const _RowChevron({
    required this.isOpen,
    required this.height,
    required this.onTap,
  });

  final bool isOpen;
  final double height;
  final VoidCallback onTap;

  @override
  State<_RowChevron> createState() => _RowChevronState();
}

class _RowChevronState extends State<_RowChevron> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final motion = MinimalMotion.of(context);
    final turn = Directionality.of(context) == TextDirection.rtl ? -.25 : .25;
    return ExcludeSemantics(
      child: MouseRegion(
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: SizedBox(
            height: widget.height,
            child: Center(
              child: AnimatedRotation(
                turns: widget.isOpen ? turn : 0,
                duration: motion.slow,
                curve: motion.curve,
                child: MinimalGlyph(
                  RawGlyph.chevronEnd,
                  size: MinimalIconSize.i16,
                  color: _over || widget.isOpen
                      ? t.foreground
                      : t.mutedForeground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
