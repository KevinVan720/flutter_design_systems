import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawClipRRect, RawBoxDecoration;

import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A column of an [AntTable].
///
/// {@category Data}
@immutable
class AntTableColumn {
  /// A column with [title].
  const AntTableColumn({required this.title, this.numeric = false, this.width});

  /// The title.
  final Widget title;

  /// Whether it has numbers, which are aligned at the end.
  final bool numeric;

  /// The width; when null, it depends on the content.
  final double? width;
}

/// Rows and columns of values.
///
/// To sort, select or open rows, use an [AntDataTable].
///
/// It scrolls sideways when it is too wide.
///
/// ```dart
/// AntTable(
///   columns: const [
///     AntTableColumn(title: Text('Stage')),
///     AntTableColumn(title: Text('Hours'), numeric: true),
///   ],
///   rows: const [
///     [Text('Research'), Text('24')],
///     [Text('Design'), Text('8')],
///   ],
/// )
/// ```
///
/// {@category Data}
class AntTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const AntTable({
    super.key,
    required this.columns,
    required this.rows,
    this.size,
    this.bordered = false,
    this.semanticLabel,
    this.style,
  });

  /// The columns.
  final List<AntTableColumn> columns;

  /// The rows. Each needs a cell for every column.
  final List<List<Widget>> rows;

  /// The size of the cells. When null, it is [AntSize.large], or
  /// [AntSize.middle] on a phone.
  final AntSize? size;

  /// Whether there are lines between the columns and around the table.
  final bool bordered;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.tableStyle]. `foregroundColor` and
  /// `textStyle` are for the rows, and `padding` is that of a cell.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      rows.every((row) => row.length == columns.length),
      'every row needs a cell for every column',
    );
    final look = AntTableLook(
      AntPart(context, [style, AntTheme.of(context).tableStyle], const {}),
      size,
      bordered: bordered,
    );
    final body = look.words;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: look.frame(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: box.hasBoundedWidth ? box.maxWidth : 0,
              ),
              child: Table(
                columnWidths: {
                  for (final (i, column) in columns.indexed)
                    i: switch (column.width) {
                      final width? => FixedColumnWidth(width),
                      null => const AntByContent(),
                    },
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      color: look.headFill,
                      border: Border(bottom: look.line),
                    ),
                    children: [
                      for (final (i, column) in columns.indexed)
                        Semantics(
                          role: SemanticsRole.columnHeader,
                          child: look.divided(
                            isLast: i == columns.length - 1,
                            isHead: true,
                            _cell(look, column, column.title, look.head),
                          ),
                        ),
                    ],
                  ),
                  for (final row in rows)
                    TableRow(
                      decoration: BoxDecoration(
                        border: Border(bottom: look.line),
                      ),
                      children: [
                        for (final (k, cell) in row.indexed)
                          look.divided(
                            isLast: k == columns.length - 1,
                            isHead: false,
                            _cell(look, columns[k], cell, body),
                          ),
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
    AntTableLook look,
    AntTableColumn column,
    Widget child,
    TextStyle style,
  ) => Padding(
    // The line under a row adds to its height.
    padding: look.cell + const EdgeInsets.only(bottom: 1),
    child: look.aligned(numeric: column.numeric, style: style, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length))
      ..add(EnumProperty<AntSize>('size', size, defaultValue: null))
      ..add(FlagProperty('bordered', value: bordered, ifTrue: 'bordered'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// The colours and sizes of a table.
class AntTableLook {
  /// Those of [part] at [size].
  AntTableLook(this.part, AntSize? size, {required this.bordered})
    : size = size ?? (part.isMobile ? AntSize.middle : AntSize.large);

  /// The part.
  final AntPart part;

  /// The size of the cells.
  final AntSize size;

  /// Whether there are lines between the columns.
  final bool bordered;

  /// The colour of the lines.
  Color get lineColor => part.look.sideColor ?? part.colors.borderSecondary;

  /// The line below a row.
  BorderSide get line => BorderSide(color: lineColor);

  /// The background of the header.
  Color get headFill =>
      Color.alphaBlend(part.colors.fillQuaternary, part.colors.container);

  /// The text style of a cell.
  TextStyle get words => part.text(part.type.base, part.ink(part.colors.text));

  /// The text style of the header.
  TextStyle get head => part.type.base.copyWith(
    fontWeight: FontWeight.w600,
    color: part.colors.text,
  );

  /// The padding of a cell.
  EdgeInsets get cell {
    final m = part.metrics;
    return part.padding(switch (size) {
      AntSize.large => EdgeInsets.all(m.base),
      AntSize.middle => EdgeInsets.symmetric(horizontal: m.xs, vertical: m.sm),
      AntSize.small => EdgeInsets.all(m.xs),
    });
  }

  /// [child], aligned for its column.
  Widget aligned({
    required bool numeric,
    required TextStyle style,
    required Widget child,
  }) => Align(
    alignment: numeric
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    heightFactor: 1,
    child: DefaultTextStyle(
      style: numeric
          ? style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
          : style,
      textAlign: numeric ? TextAlign.end : TextAlign.start,
      child: child,
    ),
  );

  /// [child] with a line after it.
  Widget divided(Widget child, {required bool isLast, required bool isHead}) {
    if (isLast || !bordered && !isHead) return child;
    return CustomPaint(
      foregroundPainter: _Divider(
        lineColor,
        height: bordered ? null : part.type.base.fontSize! * 1.6,
        atEnd: part.direction == TextDirection.ltr,
      ),
      child: child,
    );
  }

  /// The background and the corners around the rows.
  Widget frame({required Widget child}) {
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        (bordered
            ? BorderRadius.vertical(top: Radius.circular(part.corners.lg))
            : BorderRadius.vertical(top: Radius.circular(part.corners.lg)));
    final edge = bordered || part.look.side != null
        ? part.rimOr(part.colors.borderSecondary)
        : BorderSide.none;
    Widget ground = RawClipRRect(
      borderRadius: corners,
      child: ColoredBox(
        color: part.look.backgroundColor ?? part.colors.container,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            edge.width,
            edge.width,
            edge.width,
            part.look.side == null ? 0 : edge.width,
          ),
          child: child,
        ),
      ),
    );
    if (part.look.shadows case final shadows?) {
      ground = DecoratedBox(
        decoration: RawBoxDecoration(borderRadius: corners, boxShadow: shadows),
        child: ground,
      );
    }
    if (edge.style == BorderStyle.none) return ground;
    return CustomPaint(foregroundPainter: _Edge(edge, corners), child: ground);
  }
}

class _Divider extends CustomPainter {
  const _Divider(this.color, {required this.height, required this.atEnd});

  final Color color;
  final double? height;
  final bool atEnd;

  @override
  void paint(Canvas canvas, Size size) {
    final high = height ?? size.height;
    canvas.drawRect(
      Rect.fromLTWH(
        atEnd ? size.width - 1 : 0,
        (size.height - high) / 2,
        1,
        high,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Divider old) =>
      old.color != color || old.height != height || old.atEnd != atEnd;
}

class _Edge extends CustomPainter {
  const _Edge(this.side, this.corners);

  final BorderSide side;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    corners.toRRect(Offset.zero & size).deflate(side.width / 2),
    side.toPaint(),
  );

  @override
  bool shouldRepaint(_Edge old) => old.side != side || old.corners != corners;
}

/// A column width that depends on the content. The space that is left is
/// shared.
class AntByContent extends IntrinsicColumnWidth {
  /// A width that depends on the content.
  const AntByContent();

  @override
  double? flex(Iterable<RenderBox> cells) =>
      math.max(1, maxIntrinsicWidth(cells, double.infinity));
}
