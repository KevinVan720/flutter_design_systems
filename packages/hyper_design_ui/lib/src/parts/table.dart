import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A column of a [HyperTable].
///
/// {@category Containers}
@immutable
class HyperTableColumn {
  /// A column with the title [label].
  const HyperTableColumn({
    required this.label,
    this.numeric = false,
    this.flex = 1,
  }) : assert(flex > 0);

  /// The title.
  final Widget label;

  /// Whether it has numbers, which are aligned at the end.
  final bool numeric;

  /// Its share of the width that is left when each column has what its text
  /// needs.
  final double flex;
}

/// A table to read. For one that can be sorted or whose rows can be chosen, use
/// a `HyperDataTable`. A table that is too wide scrolls sideways.
///
/// ```dart
/// const HyperTable(
///   columns: [
///     HyperTableColumn(label: Text('Plan')),
///     HyperTableColumn(label: Text('A month'), numeric: true),
///   ],
///   rows: [
///     [Text('Studio'), Text('24')],
///     [Text('Team'), Text('60')],
///   ],
/// )
/// ```
///
/// {@category Containers}
class HyperTable extends StatelessWidget {
  /// A table with [rows] and [columns].
  const HyperTable({
    super.key,
    required this.columns,
    required this.rows,
    this.striped = false,
    this.semanticLabel,
    this.style,
  });

  /// The columns in their order.
  final List<HyperTableColumn> columns;

  /// The rows, each with a cell for every column.
  final List<List<Widget>> rows;

  /// Whether every second row has a grey background, for a wide table.
  final bool striped;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.tableStyle]: the text of the cells and the
  /// space around it.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      rows.every((row) => row.length == columns.length),
      'every row needs a cell for every column',
    );
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).tableStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final head = type.heading;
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
                          child: _cell(part, column, column.label, head, 40),
                        ),
                    ],
                  ),
                  for (final (i, row) in rows.indexed)
                    TableRow(
                      decoration: striped
                          ? BoxDecoration(
                              color: i.isEven
                                  ? c.wash.withValues(
                                      alpha: c.isDark ? 0.09 : 0.04,
                                    )
                                  : null,
                              borderRadius: BorderRadius.circular(
                                12 * part.feel.corners!,
                              ),
                            )
                          : null,
                      children: [
                        for (final (k, cell) in row.indexed)
                          _cell(part, columns[k], cell, body, 55),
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
    HyperPart part,
    HyperTableColumn column,
    Widget child,
    TextStyle style,
    double height,
  ) => Container(
    constraints: BoxConstraints(minHeight: part.height(height)),
    padding: part.padding(
      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
      ..add(FlagProperty('striped', value: striped, ifTrue: 'striped'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The width of a column: its share, but never less than its text needs.
class _ByWords extends IntrinsicColumnWidth {
  const _ByWords({super.flex});

  // Room that others need goes back from what a column has to spare, not from
  // its words.
  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      maxIntrinsicWidth(cells, containerWidth);
}
