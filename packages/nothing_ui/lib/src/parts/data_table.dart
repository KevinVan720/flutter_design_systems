import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'row_face.dart';

/// A column of a [NothingDataTable].
///
/// {@category Containers}
typedef NothingDataColumn<R> = RawDataColumn<R>;

/// The rows and columns of a [NothingDataTable], how they are sorted, which
/// page shows and which rows are chosen.
///
/// {@category Containers}
typedef NothingDataTableController<R> = RawDataTableController<R>;

/// A table that sorts by its headings and whose rows can be chosen.
///
/// A row that is chosen has a face, and its box is ticked. Where the columns have no room, the table goes sideways.
///
/// ```dart
/// NothingDataTable<Item>(
///   controller: stock,
///   cellBuilder: (context, item, column) => Text(
///     column.id == 'name' ? item.name : '${item.count}',
///   ),
///   onActivate: open,
/// )
/// ```
///
/// {@category Containers}
class NothingDataTable<R> extends StatelessWidget {
  /// The page [controller] shows, each cell from [cellBuilder].
  const NothingDataTable({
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
  final NothingDataTableController<R> controller;

  /// What stands in a cell.
  final Widget Function(
    BuildContext context,
    R row,
    NothingDataColumn<R> column,
  )
  cellBuilder;

  /// Whether rows can be chosen, with a box before each.
  final bool selectable;

  /// Called with a row that is opened: by Enter, or a double tap.
  final ValueChanged<R>? onActivate;

  /// A column's share of the width; 1 for each when null.
  final int Function(NothingDataColumn<R> column)? flexOf;

  /// What a screen reader calls the box that chooses the page's rows; the
  /// localized "Select all" when null.
  final String? selectAllLabel;

  /// Its look over [NothingThemeData.dataTableStyle]: the rows' face, the
  /// cells' words and padding, and the cursor.
  final NothingStyle? style;

  static const double _box = 40;

  int _flex(NothingDataColumn<R> column) => flexOf?.call(column) ?? 1;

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
    final theme = NothingTheme.of(context);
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
          mouseCursor: NothingPart.cursor(layers),
          headerRowBuilder: (context, cells) => DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                if (selectable)
                  SizedBox(
                    width: _box,
                    child: Center(
                      child: NothingCheckbox(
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
          headerBuilder: (context, column, sort, states) => _heading(
            NothingPart(context, layers, states),
            column,
            sort,
            head,
          ),
          cellBuilder: (context, row, column) {
            final part = NothingPart(context, layers, const {});
            return Padding(
              padding: part.padding(
                const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
            final part = NothingPart(context, layers, row.states);
            final least = part.look.minimumSize?.height;
            return Padding(
              padding: const EdgeInsets.only(top: 2),
              child: part.surface(
                nothingRowFace(
                  part,
                  selected: row.selected,
                  quiet: true,
                  radius: 8,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: least ?? part.rowHeight,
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
                                  child: NothingCheckbox(
                                    value: row.selected,
                                    onChanged: (_) {},
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        child: NothingOnFill(
                          fill: row.selected
                              ? part.look.backgroundColor ?? c.disc
                              : null,
                          ink: part.look.foregroundColor ?? c.ink,
                          child: _across(cells),
                        ),
                      ),
                    ],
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
    NothingPart part,
    NothingDataColumn<R> column,
    RawSortDirection? sort,
    TextStyle head,
  ) {
    final c = part.colors;
    final ink = sort != null || part.isOver ? c.ink : c.inkMuted;
    final words = Padding(
      // The words stand over the cells' own, the face a little round them.
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: nothingWords(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: column.labelWidget ?? Text(column.label)),
            if (column.sortable) ...[
              const SizedBox(width: 4),
              Builder(
                builder: (context) =>
                    part.theme.glyphs.build(context, switch (sort) {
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
        iconSize: 18,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Align(
        alignment: column.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: column.sortable
            ? part.surface(nothingRowFace(part, radius: 8), child: words)
            : words,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NothingDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
