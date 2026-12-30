/// Tables to read.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../parts/cap_label.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/list_tokens.g.dart';
import '../states.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../parts/styled_content.dart';
import '../theme.dart';
import 'lists.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

/// A column of an [ExpressiveTable].
@immutable
class ExpressiveTableColumn {
  /// A column with the heading [label].
  const ExpressiveTableColumn(this.label, {this.numeric = false, this.flex = 1})
    : assert(flex > 0, 'a column takes a share of the width');

  /// The heading.
  final Widget label;

  /// Whether it holds numbers, which are aligned at the end.
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

/// The heading of [column] as text.
String _words(ExpressiveTableColumn column) =>
    expressiveChildText(column.label) ?? '';

/// The [cell] after the heading of its [column].
String _under(ExpressiveTableColumn column, Object cell) =>
    '${_words(column)}: $cell';

/// A row of an [ExpressiveTable]. Its first cell is its name.
@immutable
class ExpressiveTableRow {
  /// A row of [cells].
  const ExpressiveTableRow(
    this.cells, {
    this.onPressed,
    this.selected = false,
    this.style,
    this.key,
  });

  /// The style of this row, over that of the table.
  final ExpressiveComponentThemeData? style;

  /// The cells, one for each column: a `String` or a widget.
  final List<Object> cells;

  /// Called when the row is pressed; null for a row that can't be pressed.
  final VoidCallback? onPressed;

  /// Whether it is selected.
  final bool selected;

  /// The key of the row.
  final Key? key;
}

/// A table to read.
///
/// In a narrow place each row is a row of a list, with the headings before its
/// values. For a table to sort and select in, use an `ExpressiveDataTable`.
///
/// ```dart
/// ExpressiveTable(columns: [ExpressiveTableColumn(Text('Plant'), flex: 2), ExpressiveTableColumn(Text('Water'), numeric: true)], rows: [ExpressiveTableRow(['Fern', '200 ml']), ExpressiveTableRow(['Cactus', '50 ml'])])
/// ```
class ExpressiveTable extends StatelessWidget {
  /// A table of [rows] with [columns].
  const ExpressiveTable({
    required this.columns,
    required this.rows,
    this.semanticLabel,
    this.style,
    this.stackBelow = RawWindowSizeClass.medium,
    super.key,
  });

  /// The style of the rows and the header, over
  /// [ExpressiveThemeData.tableTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The columns, in order.
  final List<ExpressiveTableColumn> columns;

  /// The rows, in order.
  final List<ExpressiveTableRow> rows;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The least width of the window size for a table; when it is narrower, it is
  /// a list.
  final RawWindowSizeClass stackBelow;

  /// The [row] as one text; null when a cell is a widget.
  String? _spoken(ExpressiveTableRow row) =>
      row.cells.take(columns.length).any((cell) => cell is Widget)
      ? null
      : <String>[
          for (final (i, cell) in row.cells.take(columns.length).indexed)
            _under(columns[i], cell),
        ].join(', ');

  @override
  Widget build(BuildContext context) {
    final Widget table = LayoutBuilder(
      builder: (context, box) =>
          RawWindowSizeClass.fromWidth(box.maxWidth).index < stackBelow.index ||
              !_wordsFit(context, box.maxWidth)
          ? _stacked(context)
          : _ruled(context),
    );
    final label = semanticLabel;
    return label == null
        ? table
        : Semantics(container: true, label: label, child: table);
  }

  /// Whether every column is as wide as its longest word.
  bool _wordsFit(BuildContext context, double width) {
    if (!width.isFinite || columns.isEmpty) return true;
    final t = context.expressiveTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final head = t.type.of(ExpressiveTypeKey.labelLarge);
    final body = t.type.of(ExpressiveListTokens.itemLabelTextFont);
    final room =
        width -
        ExpressiveListTokens.itemLeadingSpace -
        ExpressiveListTokens.itemTrailingSpace -
        (columns.length - 1) * ExpressiveListTokens.itemBetweenSpace;
    final flex = columns.fold<int>(0, (sum, c) => sum + c.flex);
    final painter = TextPainter(textDirection: direction, textScaler: scaler);
    try {
      bool fits(String text, TextStyle style, double column) {
        painter
          ..text = TextSpan(text: text, style: style)
          ..layout();
        return painter.minIntrinsicWidth <= column + 0.5;
      }

      for (var i = 0; i < columns.length; i++) {
        final column = room * columns[i].flex / flex;
        if (!fits(expressiveChildText(columns[i].label) ?? '', head, column)) {
          return false;
        }
        for (final row in rows) {
          final cell = i < row.cells.length ? row.cells[i] : null;
          if (cell is String && !fits(cell, body, column)) return false;
        }
      }
      return true;
    } finally {
      painter.dispose();
    }
  }

  Widget _stacked(BuildContext context) {
    final t = context.expressiveTheme;
    return ExpressiveListSection(
      children: <Widget>[
        for (final row in rows)
          Semantics(
            key: row.key,
            selected: row.selected,
            // A selected row is written in the list item's selected
            // colours (`ExpressiveListTokens.itemSelected…`) on its container.
            child: ExpressiveListTile(
              style: _tableRowStyle(
                ExpressiveComponentThemeData(
                      backgroundColor: row.selected
                          ? WidgetStatePropertyAll(
                              t.colors.role(
                                ExpressiveListTokens.itemSelectedContainerColor,
                              ),
                            )
                          : null,
                    )
                    .layeredUnder(t.tableTheme)
                    .layeredUnder(style)
                    .layeredUnder(row.style),
                row.selected,
              ),
              title: _heard(
                row,
                0,
                _cellText(
                  row.cells.isEmpty ? '' : row.cells.first,
                  row.selected
                      ? TextStyle(
                          color: t.colors.role(
                            ExpressiveListTokens.itemSelectedLabelTextColor,
                          ),
                        )
                      : null,
                ),
              ),
              subtitle: _supporting(
                row,
                row.selected
                    ? TextStyle(
                        color: t.colors.role(
                          ExpressiveListTokens.itemSelectedSupportingTextColor,
                        ),
                      )
                    : null,
              ),
              trailing: switch (_trailing(row)) {
                null => null,
                final i => _heard(row, i, row.cells[i] as Widget),
              },
              semanticLabel: _spoken(row),
              onTap: row.onPressed,
            ),
          ),
      ],
    );
  }

  Widget _cellText(Object cell, [TextStyle? style]) => cell is Widget
      ? cell
      : Builder(
          builder: (context) {
            final scope = ExpressiveStyleScope.maybeOf(context);
            final ink = scope?.style.foregroundColor?.resolve(scope.states);
            return Text(
              '$cell',
              style: (style ?? const TextStyle()).copyWith(
                color: ink ?? style?.color,
              ),
            );
          },
        );

  /// The other cells of a [row] in a list, each after its heading.
  Widget? _supporting(ExpressiveTableRow row, [TextStyle? style]) {
    final trailing = _trailing(row);
    final lines = <int>[
      for (var i = 1; i < row.cells.length && i < columns.length; i++)
        if (i != trailing) i,
    ];
    if (lines.isEmpty) return null;
    return Builder(
      builder: (context) {
        final scope = ExpressiveStyleScope.maybeOf(context);
        final ink = scope?.style.foregroundColor?.resolve(scope.states);
        final own = (style ?? const TextStyle()).copyWith(
          color: ink ?? style?.color,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final i in lines)
              _heard(row, i, switch (row.cells[i]) {
                final Widget cell => Wrap(
                  spacing: ExpressiveListTokens.itemBetweenSpace,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: Text('${_words(columns[i])}:', style: own),
                    ),
                    cell,
                  ],
                ),
                final cell => Text(_under(columns[i], cell), style: own),
              }),
          ],
        );
      },
    );
  }

  /// The index of the cell at the end of a [row] in a list.
  int? _trailing(ExpressiveTableRow row) {
    final i = row.cells
        .take(columns.length)
        .toList()
        .lastIndexWhere((cell) => cell is Widget);
    return i < 1 ? null : i;
  }

  Widget _heard(ExpressiveTableRow row, int i, Widget child) => _Heard(
    column: columns[i],
    cell: i < row.cells.length ? row.cells[i] : '',
    alone: _spoken(row) == null,
    child: child,
  );

  Widget _ruled(BuildContext context) {
    final t = context.expressiveTheme;
    final head = t.type
        .of(ExpressiveTypeKey.labelLarge)
        .copyWith(
          color: t.colors.role(ExpressiveListTokens.itemSupportingTextColor),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Cells(
          columns: columns,
          cells: <Object>[for (final c in columns) c.label],
          labels: true,
          style: head,
          numericStyle: head,
          visual: t.tableTheme.layeredUnder(style),
        ),
        for (final row in rows) ...<Widget>[
          const ExpressiveDivider(),
          _RuledRow(
            key: row.key,
            columns: columns,
            row: row,
            spoken: _spoken(row),
            style: t.tableTheme.layeredUnder(style).layeredUnder(row.style),
          ),
        ],
      ],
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
      ..add(IterableProperty<ExpressiveTableColumn>('columns', columns))
      ..add(IterableProperty<ExpressiveTableRow>('rows', rows))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<RawWindowSizeClass>(
          'stackBelow',
          stackBelow,
          defaultValue: RawWindowSizeClass.medium,
        ),
      );
  }
}

/// One cell for a screen reader.
class _Heard extends StatelessWidget {
  const _Heard({
    required this.column,
    required this.cell,
    required this.alone,
    required this.child,
  });

  final ExpressiveTableColumn column;
  final Object cell;
  final bool alone;
  final Widget child;

  @override
  Widget build(BuildContext context) => !alone
      ? ExcludeSemantics(child: child)
      : cell is Widget
      ? Semantics(label: _words(column), child: child)
      : Semantics(
          label: _under(column, cell),
          excludeSemantics: true,
          child: child,
        );
}

class _RuledRow extends StatelessWidget {
  const _RuledRow({
    required this.columns,
    required this.row,
    required this.spoken,
    required this.style,
    super.key,
  });

  final List<ExpressiveTableColumn> columns;
  final ExpressiveTableRow row;

  /// The row as one text; null when a cell is a widget.
  final String? spoken;
  final ExpressiveComponentThemeData style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final content = t.colors.role(
      row.selected
          ? ExpressiveListTokens.itemSelectedLabelTextColor
          : ExpressiveListTokens.itemLabelTextColor,
    );
    final style = t.type
        .of(ExpressiveListTokens.itemLabelTextFont)
        .copyWith(color: content);
    final cells = _Cells(
      columns: columns,
      cells: row.cells,
      visual: this.style,
      selected: row.selected,
      inheritState: row.onPressed != null,
      alone: spoken == null,
      style: style,
      numericStyle: style.copyWith(
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
    final container = row.selected
        ? t.colors.role(ExpressiveListTokens.itemSelectedContainerColor)
        : expressiveTransparent;
    final pressed = row.onPressed;
    if (pressed == null) {
      return ExpressiveSemanticsGroup(
        child: Semantics(
          selected: row.selected,
          label: spoken,
          child: ExpressiveSurface(
            // The properties a row that takes taps reads through its pressable,
            // so a still row draws as one.
            componentStyle: ExpressiveComponentThemeData(
              backgroundColor: this.style.backgroundColor,
              foregroundColor: this.style.foregroundColor,
              outline: this.style.outline,
              overlayColor: this.style.overlayColor,
              side: this.style.side,
              shape: this.style.shape,
              corners: this.style.corners,
              borderRadius: this.style.borderRadius,
              minimumSize: this.style.minimumSize,
              maximumSize: this.style.maximumSize,
              fixedSize: this.style.fixedSize,
              elevation: this.style.elevation,
              shadows: this.style.shadows,
            ),
            states: {if (row.selected) WidgetState.selected},
            shape: t.shapes.of(ExpressiveListTokens.itemContainerShape),
            color: container,
            contentColor: content,
            child: cells,
          ),
        ),
      );
    }
    return ExpressivePressable(
      componentStyle: this.style,
      shapes: ExpressivePressShapes.all(
        t.shapes.of(ExpressiveListTokens.itemContainerShape),
      ),
      motion: ExpressiveListItemBehavior.shapeMotion,
      color: container,
      contentColor: content,
      selected: row.selected,
      semanticLabel: spoken,
      onPressed: pressed,
      child: cells,
    );
  }
}

/// One row of cells.
class _Cells extends StatelessWidget {
  const _Cells({
    required this.columns,
    required this.cells,
    required this.style,
    required this.numericStyle,
    this.visual = const ExpressiveComponentThemeData(),
    this.selected = false,
    this.inheritState = false,
    this.labels = false,
    this.alone = false,
  });

  final List<ExpressiveTableColumn> columns;
  final List<Object> cells;

  /// Whether it is the header.
  final bool labels;

  /// Whether a screen reader reads each cell by itself.
  final bool alone;
  final TextStyle style;
  final TextStyle numericStyle;
  final ExpressiveComponentThemeData visual;
  final bool selected;
  final bool inheritState;

  @override
  Widget build(BuildContext context) {
    final scope = inheritState ? ExpressiveStyleScope.maybeOf(context) : null;
    Widget content(BuildContext context) {
      final inherited = ExpressiveStyleScope.maybeOf(context)!;
      final states = inherited.states;
      final resolved = inherited.style;
      TextStyle textStyle(TextStyle own) => own
          .merge(resolved.textStyle?.resolve(states))
          .copyWith(color: resolved.foregroundColor?.resolve(states));
      return ExpressiveStyledContent(
        minimumSize: const Size(
          0,
          ExpressiveListTokens.itemOneLineContainerHeight,
        ),
        padding: const EdgeInsetsDirectional.only(
          start: ExpressiveListTokens.itemLeadingSpace,
          end: ExpressiveListTokens.itemTrailingSpace,
          top: ExpressiveListTokens.itemTopSpace,
          bottom: ExpressiveListTokens.itemBottomSpace,
        ),
        center: false,
        child: Row(
          children: <Widget>[
            for (var i = 0; i < columns.length; i++) ...<Widget>[
              if (i > 0)
                const SizedBox(width: ExpressiveListTokens.itemBetweenSpace),
              Expanded(
                flex: columns[i].flex,
                child: _Heard(
                  column: columns[i],
                  cell: i < cells.length ? cells[i] : '',
                  alone: alone,
                  child: _cell(
                    i < cells.length ? cells[i] : '',
                    columns[i].numeric,
                    textStyle(columns[i].numeric ? numericStyle : style),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (scope != null) return content(context);
    return ExpressiveStyleScope(
      style: visual,
      states: {if (selected) WidgetState.selected},
      inset: EdgeInsets.zero,
      child: Builder(builder: content),
    );
  }

  Widget _cell(Object cell, bool numeric, TextStyle resolved) {
    if (labels && cell is Widget) {
      return expressiveCapLabel(
        expressiveTextChild(
          cell,
          style: resolved,
          textAlign: numeric ? TextAlign.end : TextAlign.start,
        ),
      );
    }
    if (cell is Widget) {
      return Align(
        alignment: numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: cell,
      );
    }
    // A cell's words on its row's middle, by their capitals.
    return expressiveCapLabel(
      Text(
        '$cell',
        style: resolved,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
      ),
    );
  }
}

// Keep selected-row semantics independent of whether it opens a destination.
ExpressiveComponentThemeData _tableRowStyle(
  ExpressiveComponentThemeData style,
  bool selected,
) {
  if (!selected) return style;
  WidgetStateProperty<T?>? selectedValue<T>(
    WidgetStateProperty<T?>? property,
  ) => property == null
      ? null
      : WidgetStateProperty.resolveWith(
          (states) => property.resolve({...states, WidgetState.selected}),
        );
  return ExpressiveComponentThemeData(
    backgroundColor: selectedValue(style.backgroundColor),
    foregroundColor: selectedValue(style.foregroundColor),
    outline: selectedValue(style.outline),
    overlayColor: selectedValue(style.overlayColor),
    side: selectedValue(style.side),
    shape: selectedValue(style.shape),
    corners: selectedValue(style.corners),
    padding: selectedValue(style.padding),
    minimumSize: selectedValue(style.minimumSize),
    textStyle: selectedValue(style.textStyle),
    iconSize: selectedValue(style.iconSize),
    iconColor: selectedValue(style.iconColor),
    borderRadius: selectedValue(style.borderRadius),
    maximumSize: selectedValue(style.maximumSize),
    fixedSize: selectedValue(style.fixedSize),
    alignment: style.alignment,
    mouseCursor: selectedValue(style.mouseCursor),
    elevation: selectedValue(style.elevation),
    shadows: selectedValue(style.shadows),
    tapTargetSize: style.tapTargetSize,
    motion: style.motion,
    backgroundBuilder: style.backgroundBuilder,
    foregroundBuilder: style.foregroundBuilder,
  );
}
