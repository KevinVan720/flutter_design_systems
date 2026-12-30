import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A column of a [SpectrumTable].
///
/// {@category Data}
@immutable
class SpectrumTableColumn {
  /// A column with the title [label].
  const SpectrumTableColumn({
    required this.label,
    this.numeric = false,
    this.flex = 1,
  }) : assert(flex > 0, 'flex is not over 0');

  /// The title.
  final Widget label;

  /// Whether it has numbers, which are aligned at the end.
  final bool numeric;

  /// Its share of the free width.
  final double flex;
}

/// The height of the rows of a table.
///
/// {@category Data}
enum SpectrumTableDensity {
  /// 32 high.
  compact(32),

  /// 40 high.
  regular(40),

  /// 48 high.
  spacious(48);

  const SpectrumTableDensity(this.height);

  /// The least height of a row; a quarter more for touch.
  final double height;
}

/// A table to read.
///
/// It scrolls sideways when the columns don't fit.
///
/// To sort rows, select them or show them in pages, use a [SpectrumDataTable].
///
/// ```dart
/// SpectrumTable(
///   columns: const [
///     SpectrumTableColumn(label: Text('Stage')),
///     SpectrumTableColumn(label: Text('Hours'), numeric: true),
///   ],
///   rows: const [
///     [Text('Research'), Text('24')],
///     [Text('Design'), Text('8')],
///   ],
/// )
/// ```
///
/// {@category Data}
class SpectrumTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const SpectrumTable({
    super.key,
    required this.columns,
    required this.rows,
    this.density = SpectrumTableDensity.regular,
    this.quiet = false,
    this.semanticLabel,
    this.style,
  });

  /// The columns.
  final List<SpectrumTableColumn> columns;

  /// The rows. Each needs a cell for every column.
  final List<List<Widget>> rows;

  /// The height of the rows.
  final SpectrumTableDensity density;

  /// Whether it has no border at the sides and no background.
  final bool quiet;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.tableStyle]. `foregroundColor` and
  /// `textStyle` don't change the titles of the columns. `padding` is that of a
  /// cell.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      rows.every((row) => row.length == columns.length),
      'every row needs a cell for every column',
    );
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).tableStyle,
    ], const {});
    final c = part.colors;
    final head = spectrumWeight(part.words, 700).copyWith(color: c.body);
    final body = part.text(part.words, part.ink(c.subdued));
    final line = BorderSide(color: c.gray[300]);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: SpectrumTableFrame(
        part: part,
        quiet: quiet,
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
                      decoration: BoxDecoration(
                        color: c.gray[75],
                        border: Border(
                          top: quiet ? line : BorderSide.none,
                          bottom: line,
                        ),
                      ),
                      children: [
                        for (final column in columns)
                          Semantics(
                            role: SemanticsRole.columnHeader,
                            child: _cell(part, column, column.label, head, 32),
                          ),
                      ],
                    ),
                    for (final (i, row) in rows.indexed)
                      TableRow(
                        decoration: i == rows.length - 1 && !quiet
                            ? null
                            : BoxDecoration(border: Border(bottom: line)),
                        children: [
                          for (final (k, cell) in row.indexed)
                            _cell(part, columns[k], cell, body, density.height),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(
    SpectrumPart part,
    SpectrumTableColumn column,
    Widget child,
    TextStyle style,
    double height,
  ) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: part.px(height)),
    child: Padding(
      padding: part.padding(
        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      child: Align(
        alignment: column.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: DefaultTextStyle(
          style: column.numeric
              ? style.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                )
              : style,
          softWrap: false,
          textAlign: column.numeric ? TextAlign.end : TextAlign.start,
          child: child,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length))
      ..add(FlagProperty('quiet', value: quiet, ifTrue: 'quiet'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// The width of a column: its share, and at least that of its longest cell.
class _ByWords extends IntrinsicColumnWidth {
  const _ByWords({super.flex});

  // Room that others need goes back from what a column has to spare, not from
  // its words.
  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      maxIntrinsicWidth(cells, containerWidth);
}

/// The border and the background of a table.
class SpectrumTableFrame extends StatelessWidget {
  /// A border around [child].
  const SpectrumTableFrame({
    super.key,
    required this.part,
    required this.quiet,
    required this.child,
  });

  /// The table.
  final SpectrumPart part;

  /// Whether there is no border and no background.
  final bool quiet;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (quiet) return child;
    // 6 with a pointer: a box in a page, not a card.
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.control * 0.75);
    final box = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: corners,
        border: Border.fromBorderSide(part.rimOr(part.colors.gray[300])),
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: ColoredBox(
          color: part.look.backgroundColor ?? part.colors.gray[25],
          child: Padding(
            // The line under the last row lies on the edge.
            padding: const EdgeInsets.fromLTRB(1, 1, 1, 0),
            child: child,
          ),
        ),
      ),
    );
    final shadows = part.look.shadows;
    if (shadows == null) return box;
    return DecoratedBox(
      decoration: RawBoxDecoration(borderRadius: corners, boxShadow: shadows),
      child: box,
    );
  }
}

/// The background of a row in a table or a tree.
Color spectrumRowFill(SpectrumPart part) {
  final SpectrumColors c = part.colors;
  final share = part.isSelected
      ? part.isActive
            ? 0.1
            : 0.07
      : part.isActive
      ? part.isPressed
            ? 0.1
            : 0.07
      : 0.0;
  return share == 0
      ? c.gray[25].withValues(alpha: 0)
      : Color.lerp(c.gray[25], c.gray[900], share)!;
}
