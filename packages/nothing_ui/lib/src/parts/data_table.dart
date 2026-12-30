import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'opening.dart';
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
/// A row that is chosen has a face, and its box is ticked. A row with something
/// inside ([detailBuilder]) opens below it. Where the columns have no room, the
/// table goes sideways.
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
    this.detailBuilder,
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

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// What is inside a row; null for a row with nothing inside. The arrow at the
  /// row's start, or the right and left arrow keys, open it below the row. The
  /// [controller] knows which rows are open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// A column's share of the width; 1 for each when null.
  final int Function(NothingDataColumn<R> column)? flexOf;

  /// What a screen reader calls the box that chooses the page's rows; the
  /// localized "Select all" when null.
  final String? selectAllLabel;

  /// Its look over [NothingThemeData.dataTableStyle]: the rows' face, the
  /// cells' words and padding, and the cursor.
  final NothingStyle? style;

  static const double _box = 40, _arrow = 36;

  // What stands before the first column.
  double get _before =>
      (selectable ? _box : 0) + (detailBuilder == null ? 0 : _arrow);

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
    final theme = NothingTheme.of(context);
    final layers = [style, theme.dataTableStyle];
    final c = theme.colors;
    final head = theme.textTheme.caption.copyWith(
      fontVariations: const [FontVariation.weight(500)],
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
          motion: nothingOpeningMotion,
          detailRowBuilder: (context, row, detail, animation) =>
              _detail(context, layers, detail, animation),
          mouseCursor: NothingPart.cursor(layers),
          headerRowBuilder: (context, cells) => DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                if (detailBuilder != null) const SizedBox(width: _arrow),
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
                  radius: math.min(8, part.corners.group),
                ),
                rim: false,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: least ?? part.rowHeight,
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
    List<NothingStyle?> layers,
    Widget detail,
    Animation<double> animation,
  ) {
    final part = NothingPart(context, layers, const {});
    final c = part.colors;
    return SizeTransition(
      sizeFactor: animation,
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: _before, top: 2, bottom: 6),
        child: NothingSurface(
          face: NothingFace(
            fill: c.ink.withValues(alpha: c.isDark ? 0.07 : 0.06),
            radius: math.min(12, part.corners.group),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: SizedBox(
              width: double.infinity,
              child: DefaultTextStyle(
                style: part.text(part.type.body, part.ink(c.ink)),
                child: detail,
              ),
            ),
          ),
        ),
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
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
      // Its ring is clear of the line under the headings.
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Align(
        alignment: column.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: column.sortable
            ? part.surface(
                // The ring goes round it: inside, it would lie on the words.
                nothingRowFace(
                  part,
                  radius: math.min(8, part.corners.group),
                ).copyWith(focusGap: 0),
                rim: false,
                child: words,
              )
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
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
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
    final part = NothingPart(context, const [], {
      if (_over) WidgetState.hovered,
      if (_down) WidgetState.pressed,
    });
    final c = part.colors;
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
                NothingFace(fill: part.veil, radius: part.corners.control),
                rim: false,
                shrink: 0.9,
                child: SizedBox.square(
                  dimension: 28,
                  child: AnimatedRotation(
                    turns: !widget.isOpen
                        ? 0
                        : part.direction == TextDirection.rtl
                        ? -0.25
                        : 0.25,
                    duration: rawReduceMotionOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    curve: nothingEase,
                    child: Center(
                      child: NothingIcon(
                        NothingIcons.chevronEnd,
                        size: MediaQuery.textScalerOf(context)
                            .scale(20)
                            .clamp(20, 26),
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
      ),
    );
  }
}
