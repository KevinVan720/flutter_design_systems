import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'row_face.dart';

/// A column of a [BacklitDataTable].
///
/// {@category Containers}
typedef BacklitDataColumn<R> = RawDataColumn<R>;

/// The rows and columns of a [BacklitDataTable], how they are sorted, which
/// page shows and which rows are chosen.
///
/// {@category Containers}
typedef BacklitDataTableController<R> = RawDataTableController<R>;

/// A table that sorts by its headings and whose rows can be chosen.
///
/// Rows that are chosen stand a step out of the wall; the light is only in
/// their boxes. A row with something inside ([detailBuilder]) opens into the wall
/// below it. Where the columns have no room, the table goes sideways.
///
/// ```dart
/// BacklitDataTable<Item>(
///   controller: stock,
///   cellBuilder: (context, item, column) => Text(
///     column.id == 'name' ? item.name : '${item.count}',
///   ),
///   onActivate: open,
/// )
/// ```
///
/// {@category Containers}
class BacklitDataTable<R> extends StatelessWidget {
  /// The page [controller] shows, each cell from [cellBuilder].
  const BacklitDataTable({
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
  final BacklitDataTableController<R> controller;

  /// What stands in a cell.
  final Widget Function(
    BuildContext context,
    R row,
    BacklitDataColumn<R> column,
  )
  cellBuilder;

  /// Whether rows can be chosen, with a box before each.
  final bool selectable;

  /// Called with a row that is opened: by Enter, or a double tap.
  final ValueChanged<R>? onActivate;

  /// What is inside a row; null for a row with nothing inside. The arrow at the
  /// row's start, or the right and left arrow keys, open it below the row. The
  /// [controller] knows which rows are open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// A column's share of the width; 1 for each when null.
  final int Function(BacklitDataColumn<R> column)? flexOf;

  /// What a screen reader calls the box that chooses the page's rows; the
  /// localized "Select all" when null.
  final String? selectAllLabel;

  /// Its look over [BacklitThemeData.dataTableStyle]: the rows' face and
  /// light, the cells' words and padding, and the cursor.
  final BacklitStyle? style;

  static const double _box = 48, _arrow = 44;

  // What stands before the first column.
  double get _before =>
      (selectable ? _box : 0) + (detailBuilder == null ? 0 : _arrow);

  int _flex(BacklitDataColumn<R> column) => flexOf?.call(column) ?? 1;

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
      final words = painter.width + 28 + (column.sortable ? 22 : 0);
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
    final theme = BacklitTheme.of(context);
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
          motion: const RawMotion.timed(
            duration: Duration(milliseconds: 220),
            curve: Cubic(0.2, 0.7, 0.2, 1),
          ),
          detailRowBuilder: (context, row, detail, animation) =>
              _detail(context, layers, detail, animation),
          mouseCursor: BacklitPart.cursor(layers),
          headerRowBuilder: (context, cells) => DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.rule)),
            ),
            child: Row(
              children: [
                if (detailBuilder != null) const SizedBox(width: _arrow),
                if (selectable)
                  SizedBox(
                    width: _box,
                    child: Center(
                      child: BacklitCheckbox(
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
            BacklitPart(context, layers, states),
            column,
            sort,
            head,
          ),
          cellBuilder: (context, row, column) {
            final part = BacklitPart(context, layers, const {});
            return Padding(
              padding: part.padding(
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
            final part = BacklitPart(context, layers, row.states);
            final least = part.look.minimumSize?.height;
            return Padding(
              padding: const EdgeInsets.only(top: 3),
              child: BacklitTouch(
                child: part.surface(
                  backlitRowFace(
                    part,
                    selected: row.selected,
                    lit: false,
                    radius: 16,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: least ?? part.height,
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
                                    child: BacklitCheckbox(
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

  // What is inside a row lies in an opening under it, from the row's words on.
  Widget _detail(
    BuildContext context,
    List<BacklitStyle?> layers,
    Widget detail,
    Animation<double> animation,
  ) {
    final part = BacklitPart(context, layers, const {});
    final c = part.colors;
    return SizeTransition(
      sizeFactor: animation,
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: _before, top: 3, bottom: 6),
        child: BacklitSurface(
          isWall: true,
          effects: part.effects,
          face: BacklitFace.opening(fill: c.open, radius: 16, touch: 0),
          child: Padding(
            padding: const EdgeInsets.all(14),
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
    BacklitPart part,
    BacklitDataColumn<R> column,
    RawSortDirection? sort,
    TextStyle head,
  ) {
    final c = part.colors;
    final ink = sort != null || part.isOver ? c.ink : c.inkMuted;
    final words = Padding(
      // The words stand over the cells' own, the face a little round them.
      padding: EdgeInsets.symmetric(
        horizontal: 10,
        vertical: part.isTouch ? 10 : 6,
      ),
      child: backlitWords(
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
        iconSize: 15,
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
            ? BacklitTouch(
                child: part.surface(
                  backlitRowFace(part, radius: 14),
                  child: words,
                ),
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
        DiagnosticsProperty<BacklitDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// The arrow at a row's start, which turns down as the row opens: a small panel
// under a pointer, no light of its own. The row says whether it is open, and
// opens by the arrow keys.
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
    final theme = BacklitTheme.of(context);
    final c = theme.colors;
    final turn = Directionality.of(context) == TextDirection.rtl ? -0.25 : 0.25;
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
              child: BacklitSurface(
                effects: BacklitEffects.plain,
                face: BacklitFace(
                  fill: _down
                      ? Color.lerp(c.raisedOver, c.ink, 0.12)!
                      : c.raisedOver,
                  radius: 14,
                  touch: 0,
                  opacity: _over || _down ? 1 : 0,
                ),
                child: SizedBox.square(
                  dimension: 28,
                  child: AnimatedRotation(
                    turns: widget.isOpen ? turn : 0,
                    duration: RawMotion.durationOf(
                      const RawMotion.timed(
                        duration: Duration(milliseconds: 180),
                      ),
                      mode: RawMotionScope.of(context),
                    ),
                    curve: Curves.easeOutCubic,
                    child: BacklitIcon(
                      BacklitIcons.chevronEnd,
                      size: MediaQuery.textScalerOf(context)
                          .scale(17)
                          .clamp(17, 24),
                      applyTextScaling: false,
                      color: c.inkMuted,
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
