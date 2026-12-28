import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A column of a [WeTable].
///
/// {@category Containers}
@immutable
class WeTableColumn {
  /// A column under [label].
  const WeTableColumn({
    required this.label,
    this.numeric = false,
    this.flex = 1,
  }) : assert(flex > 0);

  /// Its heading.
  final Widget label;

  /// Whether it holds figures, which stand at its end, one under the other.
  final bool numeric;

  /// Its share of the room that is left once every column has what its words
  /// need.
  final double flex;
}

/// Figures and words in rows and columns, to be read. One that sorts, or
/// whose rows are chosen, is a `WeDataTable`.
///
/// Where the columns have no room, the table goes sideways; no word breaks.
///
/// ```dart
/// const WeTable(
///   columns: [
///     WeTableColumn(label: Text('Plan')),
///     WeTableColumn(label: Text('A month'), numeric: true),
///   ],
///   rows: [
///     [Text('Studio'), Text('24')],
///     [Text('Team'), Text('60')],
///   ],
/// )
/// ```
///
/// {@category Containers}
class WeTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const WeTable({
    super.key,
    required this.columns,
    required this.rows,
    this.semanticLabel,
    this.style,
  });

  /// The columns, in reading order.
  final List<WeTableColumn> columns;

  /// The rows, from the top, each with a cell for every column.
  final List<List<Widget>> rows;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [WeThemeData.tableStyle]: the cells' words, their padding and
  /// the least height of a row.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      rows.every((row) => row.length == columns.length),
      'every row needs a cell for every column',
    );
    final part = WePart(context, [
      style,
      WeTheme.of(context).tableStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final head = type.secondary;
    final body = part.text(type.body, part.ink(c.ink));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: box.hasBoundedWidth ? box.maxWidth : 0,
            ),
            // As wide as its place, or as its words where they need more.
            child: IntrinsicWidth(
              child: Table(
                columnWidths: {
                  for (final (i, column) in columns.indexed)
                    i: _ByWords(flex: column.flex),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    children: [
                      for (final column in columns)
                        Semantics(
                          role: SemanticsRole.columnHeader,
                          child: _cell(
                            part,
                            column,
                            column.label,
                            head,
                            height: 44,
                          ),
                        ),
                    ],
                  ),
                  for (final row in rows)
                    TableRow(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: c.line, width: weLine),
                        ),
                      ),
                      children: [
                        for (final (k, cell) in row.indexed)
                          _cell(part, columns[k], cell, body, height: 56),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(
    WePart part,
    WeTableColumn column,
    Widget child,
    TextStyle style, {
    required double height,
  }) => Container(
    constraints: BoxConstraints(
      minHeight: height == 56
          ? part.look.minimumSize?.height ?? height
          : height,
    ),
    padding: part.padding(
      EdgeInsetsDirectional.only(
        start: column == columns.first ? weSide : 8,
        end: column == columns.last ? weSide : 8,
        top: 8,
        bottom: 8,
      ),
    ),
    child: Align(
      alignment: column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: DefaultTextStyle(
        style: column.numeric
            ? style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
            : style,
        softWrap: false,
        textAlign: column.numeric ? TextAlign.end : TextAlign.start,
        child: child,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A column's width: its share of the room, and never less than its words need.
class _ByWords extends IntrinsicColumnWidth {
  const _ByWords({super.flex});

  // Room that others need goes back from what a column has to spare, not from
  // its words.
  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      maxIntrinsicWidth(cells, containerWidth);
}
