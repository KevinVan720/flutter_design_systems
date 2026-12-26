import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'row_face.dart';

/// A column of an [HyperDataTable].
///
/// {@category Containers}
typedef HyperDataColumn<R> = RawDataColumn<R>;

/// The rows and columns of an [HyperDataTable], how they are sorted, which
/// page shows and which rows are chosen.
///
/// {@category Containers}
typedef HyperDataTableController<R> = RawDataTableController<R>;

/// A table that sorts by its headings and whose rows can be chosen.
///
/// A chosen row is a step darker and has a tick in its box. Where the columns have no room, the table goes sideways.
///
/// ```dart
/// HyperDataTable<Item>(
///   controller: stock,
///   cellBuilder: (context, item, column) => Text(
///     column.id == 'name' ? item.name : '${item.count}',
///   ),
///   onActivate: open,
/// )
/// ```
///
/// {@category Containers}
class HyperDataTable<R> extends StatelessWidget {
  /// The page [controller] shows, each cell from [cellBuilder].
  const HyperDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.flexOf,
    this.selectAllLabel,
    this.style,
  });

  /// The rows, the columns and the table's view of them.
  final HyperDataTableController<R> controller;

  /// What stands in a cell.
  final Widget Function(BuildContext context, R row, HyperDataColumn<R> column)
  cellBuilder;

  /// Whether rows can be chosen, with a box before each.
  final bool selectable;

  /// Called with a row that is opened: by Enter, or a double tap.
  final ValueChanged<R>? onActivate;

  /// A column's share of the width; 1 for each when null.
  final int Function(HyperDataColumn<R> column)? flexOf;

  /// What a screen reader calls the box that chooses the page's rows; the
  /// localized "Select all" when null.
  final String? selectAllLabel;

  /// Its look over [HyperThemeData.dataTableStyle]: the levers, the
  /// rows' face, the cells' words and padding, and the cursor.
  final HyperStyle? style;

  static const double _box = 44;

  int _flex(HyperDataColumn<R> column) => flexOf?.call(column) ?? 1;

  // The least width at which every column has room for its heading, and for a
  // word or two under it.
  double _least(BuildContext context, TextStyle head) {
    final scaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    );
    final all = controller.columns.fold(0, (sum, c) => sum + _flex(c));
    var least = 0.0;
    for (final column in controller.columns) {
      painter
        ..text = TextSpan(text: column.label, style: head)
        ..layout();
      final words = painter.width + 20 + (column.sortable ? 20 : 0);
      final need = math.max(words, scaler.scale(84));
      least = math.max(least, need * all / _flex(column));
    }
    painter.dispose();
    return least + (selectable ? _box : 0);
  }

  Widget _across(List<Widget> cells) => Row(
    children: [
      for (final (i, column) in controller.columns.indexed)
        Expanded(flex: _flex(column), child: cells[i]),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final layers = [style, theme.dataTableStyle];
    final c = theme.colors;
    final head = theme.textTheme.caption.copyWith(
      fontVariations: const [FontVariation.weight(500)],
    );
    // Tab goes through the box and the headings, then the rows.
    final table = FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => RawDataTable<R>(
          controller: controller,
          selectable: selectable,
          onActivate: onActivate,
          mouseCursor: HyperPart.cursor(layers),
          headerRowBuilder: (context, cells) => DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.rule, width: 0.5)),
            ),
            child: Row(
              children: [
                if (selectable)
                  SizedBox(
                    width: _box,
                    child: Center(
                      child: HyperCheckbox(
                        value: switch (controller.pageSelection) {
                          RawDataTableSelection.all => true,
                          RawDataTableSelection.some => null,
                          RawDataTableSelection.none => false,
                        },
                        tristate: true,
                        semanticLabel:
                            selectAllLabel ??
                            RawWidgetsLocalizations.of(context)
                                .selectAllButtonLabel,
                        onChanged: (_) => controller.togglePage(),
                      ),
                    ),
                  ),
                Expanded(child: _across(cells)),
              ],
            ),
          ),
          headerBuilder: (context, column, sort, states) =>
              _heading(HyperPart(context, layers, states), column, sort, head),
          cellBuilder: (context, row, column) {
            final part = HyperPart(context, layers, const {});
            return Padding(
              padding: part.padding(
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              child: Align(
                alignment: column.numeric
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: DefaultTextStyle(
                  style: part
                      .text(theme.textTheme.body, part.ink(c.ink))
                      .copyWith(
                        fontFeatures: column.numeric
                            ? const [FontFeature.tabularFigures()]
                            : null,
                      ),
                  textAlign: column.numeric ? TextAlign.end : TextAlign.start,
                  child: cellBuilder(context, row, column),
                ),
              ),
            );
          },
          rowBuilder: (context, row, cells) {
            final part = HyperPart(context, layers, row.states);
            final least = part.look.minimumSize?.height;
            return Padding(
              padding: const EdgeInsets.only(top: 2),
              child: HyperTouch(
                child: part.surface(
                  hyperRowFace(part, selected: row.selected, radius: 14),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: least ?? part.height(52),
                    ),
                    child: Row(
                      children: [
                        if (selectable)
                          SizedBox(
                            width: _box,
                            // The row says that it is chosen, and takes the
                            // press: its box is for the eye.
                            child: ExcludeFocus(
                              child: ExcludeSemantics(
                                child: IgnorePointer(
                                  child: Center(
                                    child: HyperCheckbox(
                                      value: row.selected,
                                      onChanged: (_) {},
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Expanded(child: _across(cells)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final least = _least(context, head);
        if (box.maxWidth >= least) return table;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: least, child: table),
        );
      },
    );
  }

  Widget _heading(
    HyperPart part,
    HyperDataColumn<R> column,
    RawSortDirection? sort,
    TextStyle head,
  ) {
    final c = part.colors;
    final ink = sort != null || part.isOver ? c.ink : c.inkMuted;
    final words = Padding(
      // The words stand over the cells' own, the face a little round them.
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: hyperWords(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: column.labelWidget ?? Text(column.label)),
            if (column.sortable) ...[
              const SizedBox(width: 4),
              Builder(
                builder: (context) => HyperTheme.glyph(context, switch (sort) {
                  RawSortDirection.ascending => RawGlyph.sortAscending,
                  RawSortDirection.descending => RawGlyph.sortDescending,
                  null => RawGlyph.sortable,
                }),
              ),
            ],
          ],
        ),
        style: head.copyWith(color: ink),
        icon: sort == null && !part.isOver ? c.inkFaint : ink,
        iconSize: 14,
      ),
    );
    final cell = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: column.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: column.sortable
            ? part.surface(hyperRowFace(part, radius: 10), child: words)
            : words,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: column.sortable ? HyperPressable(child: cell) : cell,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<HyperDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
