import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/chosen.dart';
import '../../parts/well.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../list/check_indicator.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';
import '../../parts/subtle.dart';

/// The order in which a column is sorted.
enum Fluent2SortDirection {
  /// Smallest first.
  ascending,

  /// Largest first.
  descending,
}

/// The height of a table's rows.
enum Fluent2TableSize {
  /// 24 tall, with small text and without lines.
  extraSmall,

  /// 34 tall.
  small,

  /// 44 tall, the default.
  medium,
}

/// The colour of a selected row.
enum Fluent2TableSelectionAppearance {
  /// Grey, the default.
  neutral,

  /// A pale brand colour.
  brand,
}

/// A column of a [Fluent2Table].
///
/// ```dart
/// Fluent2TableColumn('Modified', minWidth: 120, sortable: true)
/// ```
@immutable
class Fluent2TableColumn {
  /// A column with the heading [label].
  const Fluent2TableColumn(
    this.label, {
    this.labelWidget,
    this.width,
    this.flex = 1,
    this.minWidth = 96,
    this.numeric = false,
    this.sortable = false,
  });

  /// The heading.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// A fixed width; when null, the column takes a share of the space by [flex].
  final double? width;

  /// The share of the free space, without a [width].
  final int flex;

  /// The least width, without a [width].
  final double minWidth;

  /// Whether it holds numbers, which are aligned at the end.
  final bool numeric;

  /// Whether a press on the heading calls [Fluent2Table.onSort].
  final bool sortable;
}

/// A cell of a [Fluent2TableRow].
///
/// ```dart
/// Fluent2TableCell('Q3 plan.docx', media: Icon(Fluent2Icons.document), primary: true)
/// ```
@immutable
class Fluent2TableCell {
  /// A cell with [text].
  const Fluent2TableCell(
    this.text, {
    this.child,
    this.description,
    this.media,
    this.primary = false,
  });

  /// The text.
  final String text;

  /// Shown instead of [text], which still names it for a screen reader.
  final Widget? child;

  /// A small line below the text.
  final String? description;

  /// An icon or an avatar before the text.
  final Widget? media;

  /// Whether it is the main cell of the row, with bold text.
  final bool primary;
}

/// A row of a [Fluent2Table].
///
/// ```dart
/// Fluent2TableRow(cells: [Fluent2TableCell('Q3 plan.docx'), Fluent2TableCell('Kai Tanaka'), Fluent2TableCell('2h ago')], onPressed: open)
/// ```
@immutable
class Fluent2TableRow {
  /// A row with [cells].
  const Fluent2TableRow({
    required this.cells,
    this.onPressed,
    this.semanticLabel,
  });

  /// The cells, one for each column.
  final List<Fluent2TableCell> cells;

  /// Called when the row is pressed. When null, a press selects the row in a
  /// table with [Fluent2Table.selected], and does nothing in others.
  final VoidCallback? onPressed;

  /// The name for a screen reader; when null, the text of the cells.
  final String? semanticLabel;
}

/// A table with a heading for each column and rows that can be sorted and
/// selected. It doesn't sort by itself: change [rows] in [onSort]. When there
/// isn't room for all columns it scrolls sideways.
///
/// ```dart
/// Fluent2Table(columns: const [Fluent2TableColumn('Name', flex: 2), Fluent2TableColumn('Modified')], rows: [Fluent2TableRow(cells: [Fluent2TableCell('Q3 plan.docx'), Fluent2TableCell('2h ago')])])
/// ```
class Fluent2Table extends StatelessWidget {
  /// A table with [columns] and [rows].
  const Fluent2Table({
    required this.columns,
    required this.rows,
    this.sortColumn,
    this.sortDirection = Fluent2SortDirection.ascending,
    this.onSort,
    this.selected,
    this.onSelectionChanged,
    this.size = Fluent2TableSize.medium,
    this.selectionAppearance = Fluent2TableSelectionAppearance.neutral,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The columns, in order.
  final List<Fluent2TableColumn> columns;

  /// The rows, in order.
  final List<Fluent2TableRow> rows;

  /// The index of the column by which the rows are sorted, marked with an
  /// arrow.
  final int? sortColumn;

  /// The direction of the arrow.
  final Fluent2SortDirection sortDirection;

  /// Called with the index of a [Fluent2TableColumn.sortable] column when its
  /// heading is pressed.
  final ValueChanged<int>? onSort;

  /// The indexes of the selected rows. When it isn't null, every row has a
  /// check box.
  final Set<int>? selected;

  /// Called with the new selection; null disables the check boxes.
  final ValueChanged<Set<int>>? onSelectionChanged;

  /// The height of the rows.
  final Fluent2TableSize size;

  /// The colour of a selected row.
  final Fluent2TableSelectionAppearance selectionAppearance;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The width of the column with the check boxes.
  static const double selectionWidth = 44;

  /// The width of that column in [context]: [selectionWidth], or the minimum
  /// tap target when that is larger.
  static double selectionWidthOf(BuildContext context) =>
      Fluent2Layout.controlExtent(context, selectionWidth);

  /// The height of the headings in [context]: 32, or the minimum tap target
  /// when that is larger.
  static double headerHeightOf(BuildContext context) =>
      Fluent2Layout.controlExtent(context, 32);

  double _rowHeight(BuildContext context) {
    final h = switch (size) {
      Fluent2TableSize.extraSmall => 24.0,
      Fluent2TableSize.small => 34.0,
      Fluent2TableSize.medium => 44.0,
    };
    return Fluent2Layout.controlExtent(context, h);
  }

  /// Its style, over [Fluent2ComponentThemes.table], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.table],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final selectable = selected != null;
    final lead = selectable ? selectionWidthOf(context) : 0.0;
    // A column's fixed and least widths grow with the reader's text, so at a
    // large text size the cells keep their words and the table scrolls,
    // rather than every cell shortening to a stub.
    final grow = math.max(1.0, MediaQuery.textScalerOf(context).scale(14) / 14);
    return LayoutBuilder(
      builder: (context, box) {
        final least =
            lead +
            columns.fold<double>(
              0,
              (s, c) => s + (c.width ?? c.minWidth) * grow,
            );
        final room = box.maxWidth.isFinite ? box.maxWidth : least;
        final total = math.max(room, least);
        final widths = _widths(total - lead, grow);
        final table = SizedBox(
          width: total,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context, widths),
              for (final (i, row) in rows.indexed)
                _TableRowView(
                  table: this,
                  index: i,
                  row: row,
                  widths: widths,
                  height: _rowHeight(context),
                ),
            ],
          ),
        );
        final framed = Semantics(
          container: true,
          explicitChildNodes: true,
          label: semanticLabel,
          child: table,
        );
        if (total <= room + 0.5) return framed;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: framed,
        );
      },
    );
  }

  /// The width of each column.
  List<double> _widths(double available, double grow) {
    final widths = [for (final c in columns) (c.width ?? 0.0) * grow];
    final open = {
      for (final (i, c) in columns.indexed)
        if (c.width == null) i,
    };
    var left = math.max(
      0.0,
      available - columns.fold<double>(0, (s, c) => s + (c.width ?? 0) * grow),
    );
    while (open.isNotEmpty) {
      final flexes = open.fold<int>(0, (s, i) => s + columns[i].flex);
      final short = {
        for (final i in open)
          if (flexes == 0 ||
              left * columns[i].flex / flexes < columns[i].minWidth * grow)
            i,
      };
      if (short.isEmpty) {
        for (final i in open) {
          widths[i] = left * columns[i].flex / flexes;
        }
        break;
      }
      for (final i in short) {
        widths[i] = columns[i].minWidth * grow;
        left = math.max(0.0, left - columns[i].minWidth * grow);
      }
      open.removeAll(short);
    }
    return widths;
  }

  Widget _header(BuildContext context, List<double> widths) {
    final t = context.fluent2Theme;
    final all = selected;
    final change = onSelectionChanged;
    final Widget? check = all == null
        ? null
        : SizedBox(
            width: selectionWidthOf(context),
            child: _SelectCell(
              checked: all.isEmpty
                  ? false
                  : all.length >= rows.length
                  ? true
                  : null,
              label: Fluent2Localizations.of(context).selectAllRows,
              onTap: change == null || rows.isEmpty
                  ? null
                  : () => change(
                      all.length >= rows.length
                          ? <int>{}
                          : {for (var i = 0; i < rows.length; i++) i},
                    ),
            ),
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: size == Fluent2TableSize.extraSmall
            ? null
            : Border(
                bottom: BorderSide(
                  color: fluent2Step(t, t.colors.neutralStroke2),
                ),
              ),
      ),
      child: SizedBox(
        height: headerHeightOf(context),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?check,
            for (final (i, column) in columns.indexed)
              SizedBox(
                width: widths[i],
                child: _HeaderCell(
                  column: column,
                  sorted: sortColumn == i ? sortDirection : null,
                  onTap: column.sortable && onSort != null
                      ? () => onSort!(i)
                      : null,
                  small: size == Fluent2TableSize.extraSmall,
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
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2TableColumn>('columns', columns))
      ..add(IterableProperty<Fluent2TableRow>('rows', rows))
      ..add(IntProperty('sortColumn', sortColumn, defaultValue: null))
      ..add(
        EnumProperty<Fluent2SortDirection>(
          'sortDirection',
          sortDirection,
          defaultValue: Fluent2SortDirection.ascending,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<int>?>.has('onSort', onSort))
      ..add(IterableProperty<int>('selected', selected, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<int>>?>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        EnumProperty<Fluent2TableSize>(
          'size',
          size,
          defaultValue: Fluent2TableSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2TableSelectionAppearance>(
          'selectionAppearance',
          selectionAppearance,
          defaultValue: Fluent2TableSelectionAppearance.neutral,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({
    required this.column,
    required this.sorted,
    required this.onTap,
    required this.small,
  });

  final Fluent2TableColumn column;
  final Fluent2SortDirection? sorted;
  final VoidCallback? onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final type = small ? t.caption1 : t.body1;
    Widget face(Color ink, Color fill) {
      final words = Flexible(
        child: fluent2CapCentred(
          fluent2Text(
            column.labelWidget ?? Text(column.label),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.c(ink),
          ),
        ),
      );
      final arrow = sorted == null
          ? null
          : Padding(
              padding: EdgeInsets.only(top: t.spacing.xxs),
              child: Icon(
                sorted == Fluent2SortDirection.ascending
                    ? Fluent2Icons.arrowUp
                    : Fluent2Icons.arrowDown,
                size: Fluent2IconSize.i12,
                color: ink,
              ),
            );
      return Container(
        color: fill,
        padding: EdgeInsets.symmetric(horizontal: t.spacing.s),
        alignment: column.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: t.spacing.xs,
          children: [words, ?arrow],
        ),
      );
    }

    if (!column.sortable) {
      return Semantics(
        container: true,
        header: true,
        label: column.label,
        excludeSemantics: true,
        child: face(t.textPrimary, t.colors.transparentBackground),
      );
    }
    return Fluent2Pressable(
      onPressed: onTap,
      semanticLabel: Fluent2Localizations.of(context).sortBy(column.label),
      value: sorted == null
          ? null
          : sorted == Fluent2SortDirection.ascending
          ? 'ascending'
          : 'descending',
      builder: (context, states) => face(
        states.press.pick(
          t.colors.neutralForeground1,
          t.colors.neutralForeground1Hover,
          t.colors.neutralForeground1Pressed,
          t.textDisabled,
        ),
        states.press.pick(
          t.colors.subtleBackground,
          fluent2SubtleStep(t, t.colors.subtleBackgroundHover),
          fluent2SubtleStep(t, t.colors.subtleBackgroundPressed),
        ),
      ),
    );
  }
}

class _SelectCell extends StatelessWidget {
  const _SelectCell({
    required this.checked,
    required this.label,
    required this.onTap,
  });

  final bool? checked;
  final String label;
  final VoidCallback? onTap;

  @override
  // The state goes on the node that speaks, as a check box's does.
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Fluent2Pressable(
      onPressed: onTap,
      semanticLabel: label,
      checked: checked ?? false,
      mixed: checked == null,
      builder: (context, states) => Center(
        child: Fluent2CheckIndicator(checked: checked, press: states.press),
      ),
    ),
  );
}

class _TableRowView extends StatelessWidget {
  const _TableRowView({
    required this.table,
    required this.index,
    required this.row,
    required this.widths,
    required this.height,
  });

  final Fluent2Table table;
  final int index;
  final Fluent2TableRow row;
  final List<double> widths;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final picked = table.selected;
    final on = picked?.contains(index) ?? false;
    final change = table.onSelectionChanged;
    final VoidCallback? toggle = picked == null || change == null
        ? null
        : () => change(on ? ({...picked}..remove(index)) : {...picked, index});
    final press = row.onPressed ?? toggle;
    final small = table.size == Fluent2TableSize.extraSmall;
    final spoken =
        row.semanticLabel ??
        [
          for (final cell in row.cells)
            [
              cell.text,
              if (cell.description != null) cell.description!,
            ].join(', '),
        ].join('; ');

    // [over]: the pointer is on the row's select cell, which stands over
    // the row: the row is under the pointer still, as Fluent's TableRow is
    // anywhere in it.
    Widget face(Fluent2Press state, {bool over = false}) {
      final shown = over && state == Fluent2Press.rest
          ? Fluent2Press.hover
          : state;
      final fill = on
          ? (table.selectionAppearance == Fluent2TableSelectionAppearance.brand
                ? fluent2BrandWell(t)
                : fluent2SubtleStep(t, t.colors.subtleBackgroundSelected))
          : state == Fluent2Press.disabled
          ? t.colors.subtleBackground
          : shown.pick(
              t.colors.subtleBackground,
              fluent2SubtleStep(t, t.colors.subtleBackgroundHover),
              fluent2SubtleStep(t, t.colors.subtleBackgroundPressed),
            );
      // A chosen row keeps its fill under the pointer, and its words theirs.
      final step = on ? Fluent2Press.rest : shown;
      // The row's fill eases between states, as every Fluent 2 surface's
      // does.
      return fluent2EasedColors(
        [fill],
        (context, inks) => Container(
          constraints: BoxConstraints(minHeight: height),
          decoration: BoxDecoration(
            color: inks.first,
            border: small
                ? null
                : Border(
                    bottom: BorderSide(
                      color: fluent2Step(t, t.colors.neutralStroke2),
                    ),
                  ),
          ),
          child: Row(
            children: [
              if (picked != null)
                SizedBox(width: Fluent2Table.selectionWidthOf(context)),
              for (final (i, column) in table.columns.indexed)
                SizedBox(
                  width: widths[i],
                  child: _CellView(
                    cell: i < row.cells.length
                        ? row.cells[i]
                        : const Fluent2TableCell(''),
                    numeric: column.numeric,
                    small: small,
                    ink: fluent2RowInk(t.colors, step, chosen: on),
                    quiet: fluent2RowQuietInk(t.colors, step, chosen: on),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    Widget body({bool over = false}) => press == null
        ? Semantics(
            container: true,
            label: spoken,
            selected: picked == null ? null : on,
            excludeSemantics: true,
            child: face(Fluent2Press.rest),
          )
        : Semantics(
            container: true,
            child: Fluent2Pressable(
              onPressed: press,
              semanticLabel: spoken,
              selected: picked == null ? null : on,
              builder: (context, states) => face(states.press, over: over),
            ),
          );
    if (picked == null) return body();
    return _Over(
      builder: (context, over) => Stack(
        children: [
          body(over: over),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: Fluent2Table.selectionWidthOf(context),
            child: _SelectCell(
              checked: on,
              label: Fluent2Localizations.of(context).selectRow(
                row.cells.isEmpty
                    ? Fluent2Localizations.of(context).row
                    : row.cells.first.text,
              ),
              onTap: toggle,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tells [builder] whether the pointer is over the row.
class _Over extends StatefulWidget {
  const _Over({required this.builder});

  final Widget Function(BuildContext context, bool over) builder;

  @override
  State<_Over> createState() => _OverState();
}

class _OverState extends State<_Over> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: widget.builder(context, _over),
  );
}

class _CellView extends StatelessWidget {
  const _CellView({
    required this.cell,
    required this.numeric,
    required this.small,
    required this.ink,
    required this.quiet,
  });

  final Fluent2TableCell cell;
  final bool numeric;
  final bool small;

  /// The colours of the text and of the description.
  final Color ink;
  final Color quiet;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final description = cell.description;
    final media = cell.media;
    final base = small ? t.caption1 : t.body1;
    final main = cell.primary ? base.strong : base;
    final head = fluent2Text(
      cell.child ?? Text(cell.text),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: numeric ? TextAlign.end : TextAlign.start,
      style: (numeric ? main.figuresIn(t) : main).c(ink),
    );
    // Words alone stand on the row's middle by their capitals.
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: numeric
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (description == null) fluent2CapCentred(head) else head,
        if (description != null)
          Text(
            description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.caption1.c(quiet),
          ),
      ],
    );
    final glyph = small
        ? Fluent2IconSize.i16
        : cell.primary
        ? Fluent2IconSize.i24
        : Fluent2IconSize.i20;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: t.spacing.s,
        vertical: t.spacing.xxs,
      ),
      child: Row(
        spacing: t.spacing.s,
        children: [
          if (media != null)
            IconTheme.merge(
              data: IconThemeData(size: glyph, color: quiet),
              child: media,
            ),
          Expanded(child: words),
        ],
      ),
    );
  }
}
