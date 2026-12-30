import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'row_face.dart';

/// A column of an [OneDataTable].
///
/// {@category Containers}
typedef OneDataColumn<R> = RawDataColumn<R>;

/// The rows and columns of an [OneDataTable], how they are sorted, which
/// page shows and which rows are chosen.
///
/// {@category Containers}
typedef OneDataTableController<R> = RawDataTableController<R>;

/// A table that sorts by its headings and whose rows can be chosen.
///
/// A chosen row is a step darker and has a tick in its box. A row with something
/// inside ([detailBuilder]) opens below it. Where the columns have no room, the
/// table goes sideways.
///
/// ```dart
/// OneDataTable<Item>(
///   controller: stock,
///   cellBuilder: (context, item, column) => Text(
///     column.id == 'name' ? item.name : '${item.count}',
///   ),
///   onActivate: open,
/// )
/// ```
///
/// {@category Containers}
class OneDataTable<R> extends StatelessWidget {
  /// The page [controller] shows, each cell from [cellBuilder].
  const OneDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.flexOf,
    this.selectAllLabel,
    this.style,
  });

  /// The rows, the columns and the table's view of them.
  final OneDataTableController<R> controller;

  /// What stands in a cell.
  final Widget Function(BuildContext context, R row, OneDataColumn<R> column)
  cellBuilder;

  /// Whether rows can be chosen, with a box before each.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// What is inside a row; null for a row with nothing inside. The arrow at the
  /// row's start, or the right and left arrow keys, open it below the row. The
  /// [controller] knows which rows are open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// A column's share of the width; 1 for each when null.
  final int Function(OneDataColumn<R> column)? flexOf;

  /// What a screen reader calls the box that chooses the page's rows; the
  /// localized "Select all" when null.
  final String? selectAllLabel;

  /// Its look over [OneThemeData.dataTableStyle]: the feel, the
  /// rows' face, the cells' words and padding, and the cursor.
  final OneStyle? style;

  static const double _box = 40, _arrow = 40;

  // What stands before the first column.
  double get _before =>
      (selectable ? _box : 0) + (detailBuilder == null ? 0 : _arrow);

  int _flex(OneDataColumn<R> column) => flexOf?.call(column) ?? 1;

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
    return least + _before;
  }

  Widget _across(List<Widget> cells) => Row(
    children: [
      for (final (i, column) in controller.columns.indexed)
        Expanded(flex: _flex(column), child: cells[i]),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final layers = [style, theme.dataTableStyle];
    final c = theme.colors;
    final head = theme.textTheme.caption.copyWith(
      fontVariations: const [FontVariation.weight(600)],
    );
    // Tab goes through the box and the headings, then the rows.
    Widget table({double? inView}) => FocusTraversalGroup(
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
          detailBuilder: detailBuilder,
          viewportWidth: inView,
          motion: OneMotion.fold,
          detailRowBuilder: (context, row, detail, animation) =>
              _detail(context, layers, detail, animation),
          mouseCursor: OnePart.cursor(layers),
          headerRowBuilder: (context, cells) => DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.rule, width: 0.5)),
            ),
            child: Row(
              children: [
                if (detailBuilder != null) const SizedBox(width: _arrow),
                if (selectable)
                  SizedBox(
                    width: _box,
                    child: Center(
                      child: OneCheckbox(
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
              _heading(OnePart(context, layers, states), column, sort, head),
          cellBuilder: (context, row, column) {
            final part = OnePart(context, layers, const {});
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
            final part = OnePart(context, layers, row.states);
            final least = part.look.minimumSize?.height;
            return Padding(
              padding: const EdgeInsets.only(top: 2),
              child: part.surface(
                oneRowFace(part, selected: row.selected, radius: 14),
                isQuiet: !row.selected,
                rim: false,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: least ?? part.height(52),
                  ),
                  child: Row(
                    children: [
                      if (detailBuilder != null)
                        SizedBox(
                          width: _arrow,
                          child: switch (row.toggleExpanded) {
                            null => null,
                            final toggle => _RowArrow(
                              isOpen: row.isExpanded,
                              onTap: toggle,
                            ),
                          },
                        ),
                      if (selectable)
                        SizedBox(
                          width: _box,
                          // The row says that it is chosen, and takes the
                          // press: its box is for the eye.
                          child: ExcludeFocus(
                            child: ExcludeSemantics(
                              child: IgnorePointer(
                                child: Center(
                                  child: OneCheckbox(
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
            );
          },
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final least = _least(context, head);
        if (box.maxWidth >= least) return table();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: least,
            child: table(inView: box.maxWidth),
          ),
        );
      },
    );
  }

  // What is inside a row lies on a grey piece under it, from the row's words on.
  Widget _detail(
    BuildContext context,
    List<OneStyle?> layers,
    Widget detail,
    Animation<double> animation,
  ) {
    final part = OnePart(context, layers, const {});
    final c = part.colors;
    return SizeTransition(
      sizeFactor: animation,
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: _before, top: 4, bottom: 8),
        child: OneSurface(
          feel: part.feel,
          face: OneFace(
            fill: c.wash.withValues(alpha: c.isDark ? 0.08 : 0.04),
            radius: 14 * part.feel.corners!,
            smooth: OneFace.running,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            child: SizedBox(
              width: double.infinity,
              child: DefaultTextStyle(
                style: part.text(part.theme.textTheme.body, part.ink(c.ink)),
                child: detail,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(
    OnePart part,
    OneDataColumn<R> column,
    RawSortDirection? sort,
    TextStyle head,
  ) {
    final c = part.colors;
    final ink = sort != null || part.isOver ? c.ink : c.inkMuted;
    final words = Padding(
      // The words stand over the cells' own, the face a little round them.
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: oneWords(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: column.labelWidget ?? Text(column.label)),
            if (column.sortable) ...[
              const SizedBox(width: 4),
              Builder(
                builder: (context) => OneTheme.glyph(context, switch (sort) {
                  RawSortDirection.ascending => RawGlyph.sortAscending,
                  RawSortDirection.descending => RawGlyph.sortDescending,
                  null => RawGlyph.sortable,
                }),
              ),
            ],
          ],
        ),
        style: head.copyWith(color: ink),
        icon: sort == null && !part.isOver ? c.inkMuted : ink,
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
            ? part.surface(
                oneRowFace(part, radius: 10),
                rim: false,
                child: words,
              )
            : words,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: column.sortable ? OnePressable(child: cell) : cell,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<OneDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// The arrow at a row's start, which turns down as the row opens. The row says
// whether it is open, and opens by the arrow keys.
class _RowArrow extends StatefulWidget {
  const _RowArrow({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  State<_RowArrow> createState() => _RowArrowState();
}

class _RowArrowState extends State<_RowArrow> {
  bool _over = false, _down = false;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, const [], {
      if (_over) WidgetState.hovered,
      if (_down) WidgetState.pressed,
    });
    final c = part.colors;
    final turn = part.direction == TextDirection.rtl ? -0.25 : 0.25;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          onTap: widget.onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: part.surface(
                OneFace(fill: c.wash.withValues(alpha: 0), radius: 100),
                rim: false,
                child: SizedBox.square(
                  dimension: 28,
                  child: OneSprung(
                    value: widget.isOpen ? turn : 0,
                    motion: OneMotion.fold,
                    builder: (context, turns, arrow) => Transform.rotate(
                      angle: turns * 2 * math.pi,
                      child: arrow,
                    ),
                    child: OneIcon(
                      OneIcons.chevronEnd,
                      size: MediaQuery.textScalerOf(context)
                          .scale(17)
                          .clamp(17, 24),
                      applyTextScaling: false,
                      color: part.isOver ? c.ink : c.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
