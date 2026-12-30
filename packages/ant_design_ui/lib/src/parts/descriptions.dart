import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawClipRRect;

import '../surface/face.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'table.dart';

/// A name with its value, in an [AntDescriptions].
///
/// {@category Containers}
@immutable
class AntDescription {
  /// The value [child] with its [label].
  const AntDescription({required this.label, required this.child});

  /// The name.
  final Widget label;

  /// The value.
  final Widget child;
}

/// The details of one thing, as names with values, such as the client and the
/// budget of a project.
///
/// ```dart
/// const AntDescriptions(
///   title: Text('Harbour film'),
///   items: [
///     AntDescription(label: Text('Client'), child: Text('City museum')),
///     AntDescription(label: Text('Budget'), child: Text('240 h')),
///   ],
/// )
/// ```
///
/// {@category Containers}
class AntDescriptions extends StatelessWidget {
  /// The details [items].
  const AntDescriptions({
    super.key,
    required this.items,
    this.title,
    this.extra,
    this.bordered = false,
    this.vertical = false,
    this.columns,
    this.size = AntSize.large,
    this.style,
  });

  /// The names and values.
  final List<AntDescription> items;

  /// A title above them.
  final Widget? title;

  /// A widget at the end of the title, such as a button.
  final Widget? extra;

  /// Whether it is a table with a border, lines and a grey background behind
  /// the names.
  final bool bordered;

  /// Whether a value is below its name instead of beside it.
  final bool vertical;

  /// How many are in a row; when null, three in a width of 768 or more, two
  /// from 576, else one.
  final int? columns;

  /// The size; a smaller one has less space between the rows.
  final AntSize size;

  /// Its style, over [AntThemeData.descriptionsStyle]. The text is that of the
  /// values; the background, the border, the corners and the shadows are for a
  /// [bordered] one.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `padding` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).descriptionsStyle,
    ], const {});
    final m = part.metrics;
    final type = part.type;
    final name = title, end = extra;
    final own = columns;
    final table = own != null
        ? _table(part, own)
        : LayoutBuilder(
            builder: (context, room) => _table(
              part,
              room.maxWidth >= 768
                  ? 3
                  : room.maxWidth >= 576
                  ? 2
                  : 1,
            ),
          );
    if (name == null && end == null) return table;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: name == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      header: true,
                      child: DefaultTextStyle(
                        style: type.large.copyWith(fontWeight: FontWeight.w600),
                        child: name,
                      ),
                    ),
            ),
            ?end,
          ],
        ),
        SizedBox(height: part.isMobile ? 12 : m.base + 4),
        table,
      ],
    );
  }

  Widget _name(AntPart part, Widget label) => DefaultTextStyle(
    style: part.type.base.copyWith(
      color: bordered ? part.colors.textSecondary : part.colors.textTertiary,
    ),
    child: label,
  );

  Widget _value(AntPart part, Widget child) => DefaultTextStyle(
    style: part.text(part.type.base, part.ink(part.colors.text)),
    child: child,
  );

  Widget _table(AntPart part, int columns) =>
      bordered ? _framed(part, columns) : _plain(part, columns);

  Widget _plain(AntPart part, int columns) {
    final m = part.metrics;
    final under = switch (size) {
      AntSize.small => m.xs,
      AntSize.middle => m.sm,
      AntSize.large => part.isMobile ? m.sm : m.base,
    };
    Widget cell(AntDescription item, {required bool ends}) => MergeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: ends ? 0 : m.base),
        child: vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: under,
                children: [_name(part, item.label), _value(part, item.child)],
              )
            : Wrap(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: _name(part, item.label)),
                      ExcludeSemantics(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 2,
                            end: 8,
                          ),
                          child: _name(part, const Text(':')),
                        ),
                      ),
                    ],
                  ),
                  _value(part, item.child),
                ],
              ),
      ),
    );
    final rows = (items.length / columns).ceil();
    return Table(
      defaultColumnWidth: const AntByContent(),
      children: [
        for (var r = 0; r < rows; r++)
          TableRow(
            children: [
              for (var i = r * columns; i < (r + 1) * columns; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : under),
                  child: i < items.length
                      ? cell(items[i], ends: (i + 1) % columns == 0)
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }

  Widget _framed(AntPart part, int columns) {
    final c = part.colors;
    final m = part.metrics;
    final line = BorderSide(color: part.look.sideColor ?? c.split);
    final room = switch (size) {
      _ when part.isMobile => const EdgeInsets.all(12),
      AntSize.small => EdgeInsets.symmetric(horizontal: m.base, vertical: m.xs),
      AntSize.middle => EdgeInsets.symmetric(horizontal: m.lg, vertical: m.sm),
      AntSize.large => EdgeInsets.symmetric(horizontal: m.lg, vertical: m.base),
    };
    final rows = (items.length / columns).ceil();
    final face = AntFace(
      fill: part.look.backgroundColor ?? c.container.withValues(alpha: 0),
      line: line.color,
      radius: part.corners.lg,
    );
    Widget cell(Widget child, {required bool isName, required bool ends}) =>
        TableCell(
          verticalAlignment: TableCellVerticalAlignment.fill,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isName ? c.fillQuaternary : null,
              border: BorderDirectional(end: ends ? BorderSide.none : line),
            ),
            child: Padding(padding: room, child: child),
          ),
        );
    // What a row is as high as: the taller of a name and its value.
    Widget high(
      Widget child, {
      required bool isName,
      required bool ends,
      required bool isLast,
    }) => TableCell(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isName ? c.fillQuaternary : null,
          border: BorderDirectional(end: ends ? BorderSide.none : line),
        ),
        child: Padding(
          padding: isLast ? room : room.copyWith(bottom: room.bottom + 1),
          child: child,
        ),
      ),
    );
    TableRow row(List<Widget> cells, {required bool isLast}) => TableRow(
      decoration: BoxDecoration(
        border: Border(bottom: isLast ? BorderSide.none : line),
      ),
      children: cells,
    );
    Widget at(int i, {required bool isName}) {
      final has = i < items.length;
      final ends = !has || i == items.length - 1 && !isName;
      final Widget child = !has
          ? const SizedBox.shrink()
          : isName
          ? _name(part, items[i].label)
          : _value(part, items[i].child);
      return isName && !vertical
          ? cell(child, isName: has, ends: ends)
          : high(
              child,
              isName: isName && has,
              ends: ends || (i + 1) % columns == 0,
              isLast: i ~/ columns == rows - 1 && !isName,
            );
    }

    return part.surface(
      face,
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: RawClipRRect(
          borderRadius: part.cornersOf(face),
          child: Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            defaultColumnWidth: const AntByContent(),
            children: [
              for (var r = 0; r < rows; r++)
                if (vertical) ...[
                  row([
                    for (var i = r * columns; i < (r + 1) * columns; i++)
                      at(i, isName: true),
                  ], isLast: false),
                  row([
                    for (var i = r * columns; i < (r + 1) * columns; i++)
                      at(i, isName: false),
                  ], isLast: r == rows - 1),
                ] else
                  row([
                    for (var i = r * columns; i < (r + 1) * columns; i++) ...[
                      at(i, isName: true),
                      at(i, isName: false),
                    ],
                  ], isLast: r == rows - 1),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('bordered', value: bordered, ifTrue: 'bordered'))
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'))
      ..add(IntProperty('columns', columns, defaultValue: null))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
