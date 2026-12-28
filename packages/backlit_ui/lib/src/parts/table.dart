import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A column of a [BacklitTable].
///
/// {@category Containers}
@immutable
class BacklitTableColumn {
  /// A column under [label].
  const BacklitTableColumn({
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
/// whose rows are chosen, is a `BacklitDataTable`.
///
/// Where the columns have no room, the table goes sideways; no word breaks.
///
/// ```dart
/// const BacklitTable(
///   columns: [
///     BacklitTableColumn(label: Text('Plan')),
///     BacklitTableColumn(label: Text('A month'), numeric: true),
///   ],
///   rows: [
///     [Text('Studio'), Text('24')],
///     [Text('Team'), Text('60')],
///   ],
/// )
/// ```
///
/// {@category Containers}
class BacklitTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const BacklitTable({
    super.key,
    required this.columns,
    required this.rows,
    this.striped = false,
    this.semanticLabel,
    this.style,
  });

  /// The columns, in reading order.
  final List<BacklitTableColumn> columns;

  /// The rows, from the top, each with a cell for every column.
  final List<List<Widget>> rows;

  /// Whether every second row has a panel behind it, in place of the lines.
  final bool striped;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.tableStyle]: the cells' words and their padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      rows.every((row) => row.length == columns.length),
      'every row needs a cell for every column',
    );
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).tableStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final head = type.caption.copyWith(
      fontVariations: const [FontVariation.weight(500)],
    );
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
                    decoration: _under(c.rule),
                    children: [
                      for (final column in columns)
                        Semantics(
                          role: SemanticsRole.columnHeader,
                          child: _cell(part, column, column.label, head),
                        ),
                    ],
                  ),
                  for (final (i, row) in rows.indexed)
                    TableRow(
                      decoration: striped
                          ? BoxDecoration(
                              color: i.isEven ? c.panel : null,
                              borderRadius: BorderRadius.circular(14),
                            )
                          : i == rows.length - 1
                          ? null
                          : _under(c.rule),
                      children: [
                        for (final (k, cell) in row.indexed)
                          _cell(part, columns[k], cell, body),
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
    BacklitPart part,
    BacklitTableColumn column,
    Widget child,
    TextStyle style,
  ) => Padding(
    padding: part.padding(
      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

  static BoxDecoration _under(Color color) => BoxDecoration(
    border: Border(bottom: BorderSide(color: color)),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length))
      ..add(FlagProperty('striped', value: striped, ifTrue: 'striped'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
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
