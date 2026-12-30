import '../helpers/slots.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/column_plan.dart';
import '../helpers/controls.dart';
import '../helpers/edge_fade.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'pressable.dart';
import 'status.dart';
import 'tag.dart';

/// Sizes of a table.
abstract final class _TableMetrics {
  static const double header = 30;
  static const double row = 40;
  static const double inset = MinimalChromeMetrics.gutter;
  static const double headerType = 11;
  static const double sortGlyph = 12;
  static const double sortGap = 2;
  static const double cellPad = 6;
}

/// A column of a [MinimalTable]. Without a [width] it shares what the others
/// leave, by [flex].
///
/// ```dart
/// MinimalColumn('Qty', width: 44, numeric: true, sortable: true)
/// ```
@immutable
class MinimalColumn {
  /// A column labelled [label].
  const MinimalColumn(
    this.label, {
    this.width,
    this.flex = 1,
    this.numeric = false,
    this.mono = false,
    this.sortable = false,
    this.alignEnd,
  }) : assert(width == null || width > 0, 'a fixed column has a width');

  /// Its label, shown in capitals.
  final String label;

  /// Its width. It grows with the reader's text size, and can shrink to its
  /// content; null shares the rest.
  final double? width;

  /// Its share of the width that is left over, without a [width].
  final int flex;

  /// Whether it holds numbers: in Geist Mono, at the end.
  final bool numeric;

  /// Whether it holds ids or codes: in Geist Mono, in grey.
  final bool mono;

  /// Whether pressing its label calls [MinimalTable.onSort].
  final bool sortable;

  /// Whether its cells stand at the end. When null, only [numeric] ones do.
  final bool? alignEnd;

  bool get _end => alignEnd ?? numeric;
}

/// A cell of a [MinimalTableRow]: a text, a status badge or any widget.
///
/// ```dart
/// MinimalCell.badge('Ready', tone: MinimalTone.success)
/// ```
@immutable
class MinimalCell {
  /// A text.
  const MinimalCell(String this.text, {this.strong = false, this.tone})
    : child = null,
      badge = false;

  /// A [MinimalStatusBadge] labelled [text].
  const MinimalCell.badge(String this.text, {this.tone = MinimalTone.neutral})
    : child = null,
      strong = false,
      badge = true;

  /// Any widget. It isn't measured, so give its column a [MinimalColumn.width].
  const MinimalCell.widget(Widget this.child)
    : text = null,
      strong = false,
      tone = null,
      badge = false;

  /// The text.
  final String? text;

  /// The widget in place of a text.
  final Widget? child;

  /// Whether the text stands out, for the name of the row.
  final bool strong;

  /// What the value means, which gives it its colour.
  final MinimalTone? tone;

  /// Whether it is a status badge.
  final bool badge;
}

/// The opacity of a faded row.
const double _faded = 0.7;

/// A row of a [MinimalTable], with a cell for each column.
///
/// ```dart
/// MinimalTableRow([MinimalCell('1039'), MinimalCell('Jonas Weber')], faded: true)
/// ```
@immutable
class MinimalTableRow {
  /// A row of [cells].
  const MinimalTableRow(
    this.cells, {
    this.faded = false,
    this.selected = false,
    this.onPressed,
    this.semanticLabel,
  });

  /// The cells, one for each column.
  final List<MinimalCell> cells;

  /// Whether it is paler, for something that is done or closed.
  final bool faded;

  /// Whether it is selected.
  final bool selected;

  /// Called when pressed; null calls [MinimalTable.onRowPressed].
  final VoidCallback? onPressed;

  /// What a screen reader reads for the row; null reads its cells.
  final String? semanticLabel;
}

/// A table. Your app sorts it: [onSort] gives the column, and the app passes
/// the rows in the new order. For one that sorts, filters and pages by itself,
/// use a `MinimalDataTable`.
///
/// With a limited height its rows scroll under the header; in a scrolling page
/// use [MinimalTable.sliver]. When the columns don't fit, the table scrolls
/// sideways.
///
/// ```dart
/// MinimalTable(columns: const [MinimalColumn('#', width: 40, mono: true), MinimalColumn('Customer'), MinimalColumn('Qty', width: 38, numeric: true)], rows: [for (final o in orders) MinimalTableRow([MinimalCell(o.id), MinimalCell(o.name, strong: true), MinimalCell('${o.qty}')])], onRowPressed: open)
/// ```
class MinimalTable extends StatelessWidget {
  /// A table of [rows] with [columns].
  const MinimalTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowPressed,
    this.sortColumn,
    this.sortAscending = true,
    this.onSort,
    this.emptyLabel,
    this.minWidth,
    this.style,
  }) : _sliver = false;

  /// A table for a `CustomScrollView`, whose header stays at the top while its
  /// rows scroll. When it scrolls sideways, the header scrolls away too.
  const MinimalTable.sliver({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowPressed,
    this.sortColumn,
    this.sortAscending = true,
    this.onSort,
    this.emptyLabel,
    this.minWidth,
    this.style,
  }) : _sliver = true;

  /// The columns.
  final List<MinimalColumn> columns;

  /// The rows.
  final List<MinimalTableRow> rows;

  /// Called with the index of the row that is pressed; null for rows that can't
  /// be pressed.
  final ValueChanged<int>? onRowPressed;

  /// The index of the column the rows are sorted by, which gets an arrow.
  final int? sortColumn;

  /// Whether they are sorted from low to high.
  final bool sortAscending;

  /// Called with the index of the column whose label is pressed, and whether to
  /// sort from low to high; null for a table that can't be sorted.
  final void Function(int column, bool ascending)? onSort;

  /// Shown when there are no rows; [MinimalLocalizations.noRows] when null.
  final Widget? emptyLabel;

  /// The least width of the table; where there is less room it scrolls
  /// sideways. It is never less than the columns need.
  final double? minWidth;

  /// Its style, over [MinimalComponentThemes.table]; [WidgetState.selected] is
  /// a selected row. `backgroundColor`, `shape` and the height are those of a
  /// row, `side` is the lines, `iconSize` the sort arrow.
  ///
  /// Doesn't use `depth`, `shadows`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  final bool _sliver;

  /// What each column needs for its label, its texts and its badges, at the
  /// reader's text size.
  List<MinimalPlanColumn> _plan(BuildContext context, RawStyleOf so) {
    final t = context.minimalTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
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

    // A sortable column stands at least a finger wide at a finger: its
    // header is a button.
    final floor = minimalTapTargetHeight(context);
    // The room column [i]'s header can count on from the gaps beside it,
    // half of each (_grid): a gap after a column of figures keeps its whole
    // width, any other closes to the tight gap once room is short.
    double lent(int i) {
      double half(int at) =>
          (columns[at - 1].numeric || columns[at - 1].mono
              ? MinimalColumnMetrics.gap
              : MinimalColumnMetrics.tightGap) /
          2;
      return (i > 0 ? half(i) : 0) + (i + 1 < columns.length ? half(i + 1) : 0);
    }

    MinimalPlanColumn plan(int i, MinimalColumn column) {
      var words =
          measure(
            upperCaseFor(column.label, Localizations.maybeLocaleOf(context)),
            _headerType(t),
          ) +
          (column.sortable
              ? _TableMetrics.sortGap + (so.iconSize ?? _TableMetrics.sortGlyph)
              : 0);
      var badges = 0.0;
      var widgets = false;
      for (final row in rows) {
        final cell = row.cells[i];
        switch (cell) {
          case MinimalCell(child: _?):
            widgets = true;
          case MinimalCell(:final text?, badge: true):
            badges = math.max(
              badges,
              measure(text, MinimalStatusBadge.labelStyleOf(t)) +
                  MinimalStatusBadge.padding.horizontal +
                  MinimalStatusBadge.dotSize +
                  MinimalStatusBadge.dotGap +
                  2 * t.hairline,
            );
          case MinimalCell(:final text?):
            words = math.max(
              words,
              measure(text, _cellStyle(t, column, cell, so)),
            );
        }
      }
      final content = math.max(words, badges);
      final figures = column.numeric || column.mono;
      if (column.width case final asked?) {
        final width = column.sortable ? math.max(asked, floor) : asked;
        final grown = scaler.scale(width) <= width
            ? width
            : math.min(scaler.scale(width), math.max(width, content));
        // Short of width, a sortable column gives way no narrower than the
        // floor, less the gaps' halves its header's target takes.
        return MinimalPlanColumn.fixed(
          grown,
          least: widgets
              ? null
              : math.max(
                  math.min(grown, content),
                  column.sortable ? floor - lent(i) : 0,
                ),
          figures: figures,
        );
      }
      // The floor is a run of words, so it grows with them.
      final cut = scaler.scale(MinimalColumnMetrics.minShared);
      return MinimalPlanColumn.shared(
        flex: column.flex,
        want: widgets ? math.max(content, cut) : content,
        least: math.max(badges, widgets ? cut : math.min(words, cut)),
        figures: figures,
      );
    }

    return [for (final (i, column) in columns.indexed) plan(i, column)];
  }

  @override
  Widget build(BuildContext context) {
    assert(
      rows.every((row) => row.cells.length == columns.length),
      'every MinimalTableRow has one cell per MinimalColumn',
    );
    final t = context.minimalTheme;
    final styles = [style, t.components.table];
    final so = RawStyleOf(styles, const {});
    final inset =
        so.paddingIn(context) ??
        const EdgeInsets.symmetric(
          horizontal: _TableMetrics.inset,
          vertical: _TableMetrics.cellPad,
        );
    final plan = _plan(context, so);
    final insets = inset.horizontal;
    // The width it scrolls at: the least that cuts nothing that must stay
    // whole, or [minWidth].
    final need = math.max(minWidth ?? 0, minimalLeastExtent(plan) + insets);
    // The width it scrolls at: every word whole, since it scrolls anyway.
    final whole = math.max(need, minimalWholeExtent(plan) + insets);
    // The last shared column takes what rounding leaves.
    final fill = columns.lastIndexWhere((c) => c.width == null);

    Widget headerAt(_Layout layout) => _HeaderRow(
      columns: columns,
      layout: layout,
      styles: [style, t.components.table],
      sortColumn: sortColumn,
      sortAscending: sortAscending,
      onSort: onSort,
    );
    List<Widget> bodyAt(_Layout layout) => [
      if (rows.isEmpty)
        _EmptyRow(
          label: emptyLabel ?? Text(MinimalLocalizations.of(context).noRows),
          layout: layout,
          styles: [style, t.components.table],
        )
      else
        for (final (i, row) in rows.indexed)
          _BodyRow(
            columns: columns,
            layout: layout,
            styles: [style, t.components.table],
            row: row,
            last: i == rows.length - 1,
            onPressed:
                row.onPressed ??
                (onRowPressed == null ? null : () => onRowPressed!(i)),
          ),
    ];
    _Layout layoutAt(double width) => (
      plan: minimalPlanColumns(plan, width - insets),
      fill: fill < 0 ? null : fill,
      inset: inset,
    );

    final sorts = onSort != null && columns.any((c) => c.sortable);
    if (_sliver) {
      // A sliver's constraints change with every scrolled frame; the rows
      // are laid out again only when the width does.
      double? laidFor;
      late Widget header;
      late List<Widget> body;
      return SliverLayoutBuilder(
        builder: (context, constraints) {
          final scrolls = constraints.crossAxisExtent < need;
          final width = scrolls ? whole : constraints.crossAxisExtent;
          if (laidFor != width) {
            final layout = layoutAt(width);
            header = headerAt(layout);
            body = bodyAt(layout);
            laidFor = width;
          }
          if (scrolls) {
            return SliverToBoxAdapter(
              child: MinimalTableBackground(
                child: MinimalEdgeFade(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: whole,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [header, ...body],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          final t = context.minimalTheme;
          return SliverMainAxisGroup(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedHeader(
                  // A sortable band stands the tap floor tall.
                  extent:
                      math.max(
                        _TableMetrics.header,
                        sorts ? minimalTapTargetHeight(context) : 0,
                      ) +
                      2 * t.hairline,
                  child: header,
                ),
              ),
              SliverList.list(children: body),
            ],
          );
        },
      );
    }

    final boxed = LayoutBuilder(
      builder: (context, constraints) {
        // Unbounded (a sideways scroll view of the page's own), it takes
        // the width it would scroll at.
        final scrolls =
            constraints.hasBoundedWidth && constraints.maxWidth < need;
        final width = constraints.hasBoundedWidth && !scrolls
            ? constraints.maxWidth
            : whole;
        final bounded = constraints.hasBoundedHeight;
        final layout = layoutAt(width);
        final header = headerAt(layout);
        final body = bodyAt(layout);

        Widget table = bounded
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  Expanded(
                    child: ListView(padding: EdgeInsets.zero, children: body),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [header, ...body],
              );
        table = SizedBox(width: width, child: table);
        if (!scrolls) return table;
        // A table cut by the screen fades its words at the cut, so it reads
        // as scrollable rather than clipped; its band and rules stand on the
        // ground under the fade and run to the frame's edge.
        return MinimalTableBackground(
          child: MinimalEdgeFade(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: bounded
                  ? SizedBox(height: constraints.maxHeight, child: table)
                  : table,
            ),
          ),
        );
      },
    );
    return boxed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalColumn>('columns', columns))
      ..add(IterableProperty<MinimalTableRow>('rows', rows))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has('onRowPressed', onRowPressed),
      )
      ..add(IntProperty('sortColumn', sortColumn, defaultValue: null))
      ..add(
        FlagProperty(
          'sortAscending',
          value: sortAscending,
          ifFalse: 'sortAscending: false',
        ),
      )
      ..add(
        ObjectFlagProperty<void Function(int column, bool ascending)>.has(
          'onSort',
          onSort,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'emptyLabel',
          emptyLabel,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('minWidth', minWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The text style of the header.
TextStyle _headerType(MinimalThemeData t) =>
    t.label.copyWith(fontSize: _TableMetrics.headerType);

/// The text style of [cell] in [column].
TextStyle _cellStyle(
  MinimalThemeData t,
  MinimalColumn column,
  MinimalCell cell,
  RawStyleOf so,
) {
  final mono = column.numeric || column.mono;
  final tone = cell.tone;
  final style = so.text(
    mono ? t.mono : t.bodySmall,
    tone != null
        ? t.tone(tone).foreground
        : mono && !cell.strong
        ? t.mutedForeground
        : so.foregroundColor ?? t.foreground,
  );
  return cell.strong ? style.medium : style;
}

/// The widths of the columns, and the column that takes what is left over.
typedef _Layout = ({MinimalColumnPlan plan, int? fill, EdgeInsets inset});

/// [cells] in a row, at the widths of [layout].
Widget _grid(_Layout layout, List<Widget> cells, {bool lend = false}) {
  final n = cells.length;
  (double, double) side(int i) => lend ? _lent(layout, i, n) : (0.0, 0.0);
  return Padding(
    padding: EdgeInsets.only(
      left: layout.inset.left,
      right: layout.inset.right,
    ),
    child: Row(
      children: [
        for (final (i, cell) in cells.indexed) ...[
          if (i > 0)
            SizedBox(
              width: layout.plan.gapBefore(i) - side(i - 1).$2 - side(i).$1,
            ),
          if (i == layout.fill)
            Expanded(child: cell)
          else
            SizedBox(
              width: layout.plan.widths[i] + side(i).$1 + side(i).$2,
              child: cell,
            ),
        ],
      ],
    ),
  );
}

/// How much of the gaps before and after column [i] its label takes, for a
/// larger tap target.
(double, double) _lent(_Layout layout, int i, int n) => (
  i > 0 ? layout.plan.gapBefore(i) / 2 : 0.0,
  i + 1 < n ? layout.plan.gapBefore(i + 1) / 2 : 0.0,
);

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.columns,
    required this.layout,
    required this.sortColumn,
    required this.sortAscending,
    required this.onSort,
    required this.styles,
  });

  final List<MinimalColumn> columns;
  final _Layout layout;
  final List<MinimalStyle?> styles;
  final int? sortColumn;
  final bool sortAscending;
  final void Function(int column, bool ascending)? onSort;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final type = _headerType(t);
    final onSort = this.onSort;
    // On a sideways table's ground the ground draws the band and its rules
    // across the frame; the row keeps the rules' room.
    final grounded = MinimalTableBackground.of(context);
    final so = RawStyleOf(styles, const {});
    final own = so.rule(t.rule);
    final rule = grounded ? own.copyWith(color: _clear) : own;
    final wash =
        so.shape != null || so.borderRadius != null || so.corners != null
        ? so.outline(t, RawCorner.extraSmall)
        : t.shapes.mark;
    final band = Container(
      // A band whose headers sort stands at least the tap floor.
      constraints: BoxConstraints(
        minHeight: math.max(
          _TableMetrics.header,
          onSort == null ? 0 : minimalTapTargetHeight(context),
        ),
      ),
      decoration: BoxDecoration(
        color: grounded ? null : t.muted,
        border: Border(top: rule, bottom: rule),
      ),
      child: _grid(lend: true, layout, [
        for (final (i, column) in columns.indexed)
          _HeaderCell(
            column: column,
            lent: _lent(layout, i, columns.length),
            type: type,
            active: sortColumn == i,
            ascending: sortAscending,
            shape: wash,
            glyphSize: so.iconSize ?? _TableMetrics.sortGlyph,
            onPressed: column.sortable && onSort != null
                ? () => onSort(i, sortColumn == i ? !sortAscending : true)
                : null,
          ),
      ]),
    );
    if (!grounded) return band;
    return MinimalTableBackgroundRow(
      header: true,
      fill: t.muted,
      top: own,
      bottom: own,
      child: band,
    );
  }
}

/// A line that isn't visible, where the background draws it.
const Color _clear = Color(0x00000000);

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({
    required this.column,
    required this.lent,
    required this.type,
    required this.active,
    required this.ascending,
    required this.onPressed,
    required this.shape,
    required this.glyphSize,
  });

  final MinimalColumn column;
  final OutlinedBorder shape;
  final double glyphSize;

  /// How much of the gaps before and after it the cell takes.
  final (double, double) lent;
  final TextStyle type;
  final bool active;
  final bool ascending;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final ink = active ? t.foreground : t.mutedForeground;
    final text = Flexible(
      child: minimalCapLabel(
        Text(
          upperCaseFor(column.label, Localizations.maybeLocaleOf(context)),
          semanticsLabel: column.label,
          style: type.c(ink),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: column._end ? TextAlign.end : TextAlign.start,
        ),
      ),
    );
    // Only the column the rows are sorted by shows a direction, always
    // after its label; an idle sortable header prints its label alone (a
    // touch screen has no hover to reveal a glyph with).
    final glyph = column.sortable && active
        ? MinimalGlyph(
            ascending ? RawGlyph.sortAscending : RawGlyph.sortDescending,
            size: glyphSize,
            color: t.mutedForeground,
          )
        : null;
    const gap = SizedBox.square(dimension: _TableMetrics.sortGap);
    final content = Padding(
      padding: EdgeInsetsDirectional.only(start: lent.$1, end: lent.$2),
      child: Row(
        mainAxisAlignment: column._end
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          text,
          if (glyph != null) ...[gap, glyph],
        ],
      ),
    );
    if (onPressed == null) {
      return Semantics(
        header: true,
        child: SizedBox(height: _TableMetrics.header, child: content),
      );
    }
    // A sortable header fills the band, the tap floor tall: its wash is the
    // cell's whole height.
    final cell = SizedBox(
      height: math.max(_TableMetrics.header, minimalTapTargetHeight(context)),
      child: content,
    );
    return MinimalPressable(
      onPressed: onPressed,
      shape: shape,
      selected: active,
      semanticLabel:
          '${column.label}, ${!active
              ? MinimalLocalizations.of(context).sort
              : ascending
              ? MinimalLocalizations.of(context).sortedAscending
              : MinimalLocalizations.of(context).sortedDescending}',
      child: ExcludeSemantics(child: cell),
    );
  }
}

class _PinnedHeader extends SliverPersistentHeaderDelegate {
  _PinnedHeader({required this.extent, required this.child});

  final double extent;
  final Widget child;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => SizedBox(height: extent, child: child);

  @override
  bool shouldRebuild(_PinnedHeader oldDelegate) =>
      oldDelegate.extent != extent || oldDelegate.child != child;
}

class _BodyRow extends StatelessWidget {
  const _BodyRow({
    required this.columns,
    required this.layout,
    required this.row,
    required this.last,
    required this.styles,
    this.onPressed,
  });

  final List<MinimalColumn> columns;
  final _Layout layout;
  final MinimalTableRow row;

  /// Whether it is the last row, which has no line below.
  final bool last;
  final List<MinimalStyle?> styles;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // On a sideways table's ground the ground draws the wash and the rule
    // across the frame.
    final grounded = MinimalTableBackground.of(context);
    final so = RawStyleOf(styles, {if (row.selected) WidgetState.selected});
    final fill = so.backgroundColor ?? (row.selected ? t.selection : null);
    final rule = so.rule(t.rule);
    final OutlinedBorder? face =
        so.shape != null || so.borderRadius != null || so.corners != null
        ? so.outline(t, RawCorner.none)
        : null;
    Widget content = Container(
      // A row that opens stands at least the tap floor (40 at a finger).
      constraints: so.boxConstraints(
        BoxConstraints(
          minHeight: math.max(
            _TableMetrics.row,
            onPressed == null ? 0 : minimalTapTargetHeight(context),
          ),
        ),
      ),
      alignment: AlignmentDirectional.centerStart,
      // The selected row is said by the selection's wash alone: the one
      // wash the look allows, and no bar of the accent beside it.
      decoration: fill == null || grounded
          ? null
          : face == null
          ? BoxDecoration(color: fill)
          : minimalFrame(face, fill: fill),
      // The rule is painted over the row's foot, so the cells are centred
      // on the whole row, the rule's pixel with it. The last row has none:
      // the table's end, or its card's edge, divides it from what follows.
      foregroundDecoration: last || grounded
          ? null
          : BoxDecoration(border: Border(bottom: rule)),
      child: _grid(layout, [
        for (final (i, column) in columns.indexed)
          _Cell(column: column, cell: row.cells[i], layout: layout, so: so),
      ]),
    );
    if (row.faded) content = Opacity(opacity: _faded, child: content);
    // A row with its own announcement says that instead of its cells.
    if (row.semanticLabel != null) content = ExcludeSemantics(child: content);
    final Widget pressed = onPressed == null
        ? Semantics(
            container: true,
            selected: row.selected,
            label: row.semanticLabel,
            child: content,
          )
        : MinimalPressable(
            onPressed: onPressed,
            radius: face == null ? 0 : null,
            shape: face,
            selected: row.selected ? true : null,
            semanticLabel: row.semanticLabel,
            child: content,
          );
    if (!grounded) return pressed;
    return MinimalTableBackgroundRow(
      fill: fill,
      bottom: last ? BorderSide.none : rule,
      opacity: row.faded ? _faded : 1,
      child: pressed,
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.column,
    required this.cell,
    required this.layout,
    required this.so,
  });

  final MinimalColumn column;
  final MinimalCell cell;
  final _Layout layout;
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final align = column._end
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;
    final child = cell.child;
    final text = cell.text;
    if (child != null) return Align(alignment: align, child: child);
    if (cell.badge) {
      return Align(
        alignment: align,
        child: MinimalStatusBadge(
          Text(text ?? ''),
          tone: cell.tone ?? MinimalTone.neutral,
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(
        top: layout.inset.top,
        bottom: layout.inset.bottom,
      ),
      child: minimalCapLabel(
        Text(
          text ?? '',
          style: _cellStyle(t, column, cell, so),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: column._end ? TextAlign.end : TextAlign.start,
        ),
      ),
    );
  }
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow({
    required this.label,
    required this.layout,
    required this.styles,
  });

  final Widget label;
  final _Layout layout;
  final List<MinimalStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, const {});
    return Container(
      constraints: so.boxConstraints(
        const BoxConstraints(minHeight: _TableMetrics.row),
      ),
      alignment: AlignmentDirectional.centerStart,
      padding: EdgeInsets.only(
        left: layout.inset.left,
        right: layout.inset.right,
      ),
      child: minimalText(label, style: so.text(t.bodySmall, t.mutedForeground)),
    );
  }
}
