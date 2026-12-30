import 'dart:math' as math;
import 'dart:ui' show FontFeature, SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'light_paint.dart';
import 'wayfinding.dart' show HologramPagination;

typedef _Light = void Function(Canvas canvas, Rect rect, HologramPen pen);

// A rule of light across [rect]'s bottom: under a header, the emitter's own
// line; between rows, a faint one.
void _rule(
  Canvas canvas,
  Rect rect,
  HologramPen pen,
  Color color, {
  required bool header,
}) {
  final y = rect.bottom - 0.5;
  if (header) {
    pen.emitter(canvas, Offset(rect.left, y), Offset(rect.right, y), color);
  } else {
    pen.line(
      canvas,
      Path()
        ..moveTo(rect.left, y)
        ..lineTo(rect.right, y),
      color,
      width: 1,
      strength: 0.22,
      cap: StrokeCap.butt,
    );
  }
}

/// A column of a [HologramTable].
///
/// {@category Parts}
@immutable
class HologramTableColumn {
  /// A column with a [label].
  const HologramTableColumn(this.label, {this.flex = 1, this.numeric = false});

  /// The name in the header.
  final String label;

  /// How much of the width it takes, compared with the other columns.
  final int flex;

  /// Whether it holds numbers, which are at the end of the column with digits
  /// of equal width.
  final bool numeric;
}

/// A table to read, with a header and thin lines between the rows.
///
/// For a table to sort, select or open rows, use [HologramDataTable].
///
/// ```dart
/// HologramTable(columns: const [HologramTableColumn('Task'), HologramTableColumn('Hours', numeric: true)], rows: const [[Text('Draft'), Text('3.5')]])
/// ```
///
/// {@category Parts}
class HologramTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const HologramTable({
    super.key,
    required this.columns,
    required this.rows,
    this.striped = false,
    this.semanticLabel,
    this.style,
  });

  /// The columns.
  final List<HologramTableColumn> columns;

  /// The rows, each with a cell for every column.
  final List<List<Widget>> rows;

  /// Whether every second row has a faint surface.
  final bool striped;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.tableStyle].
  ///
  /// Uses `sideColor` for the lines, `foregroundColor` and `textStyle` for the
  /// cells, and `padding` for the space in a cell.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.tableStyle], build);
    if (own != null) return own;
    final c = theme.colors;
    final look = RawStyleOf([style, theme.tableStyle], const {});
    final rule = look.sideColor ?? c.light;
    final pad =
        look.padding(Directionality.of(context)) ??
        theme.density.padding(
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        );
    final body = theme.textTheme.body.merge(look.textStyle);
    Widget cell(int i, Widget child, {required bool header}) => Expanded(
      flex: columns[i].flex,
      child: Semantics(
        role: header ? SemanticsRole.columnHeader : SemanticsRole.cell,
        child: Padding(
          padding: pad,
          child: Align(
            alignment: columns[i].numeric
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: DefaultTextStyle.merge(
              style: header
                  ? theme.textTheme.caption.copyWith(color: c.inkMuted)
                  : body.copyWith(
                      color: look.foregroundColor ?? c.ink,
                      fontFeatures: columns[i].numeric
                          ? const [FontFeature.tabularFigures()]
                          : null,
                    ),
              textAlign: columns[i].numeric ? TextAlign.end : TextAlign.start,
              maxLines: header ? 2 : 3,
              overflow: TextOverflow.ellipsis,
              child: child,
            ),
          ),
        ),
      ),
    );
    // A node of its own: merged into a card or a section round it, the
    // table would take that section's other nodes as its rows.
    return Semantics(
      container: true,
      role: SemanticsRole.table,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            role: SemanticsRole.row,
            explicitChildNodes: true,
            child: _LightFrame(
              foreground: (canvas, rect, pen) =>
                  _rule(canvas, rect, pen, rule, header: true),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (i, column) in columns.indexed)
                    cell(i, Text(column.label), header: true),
                ],
              ),
            ),
          ),
          for (final (r, row) in rows.indexed)
            Semantics(
              container: true,
              role: SemanticsRole.row,
              explicitChildNodes: true,
              child: _LightFrame(
                background: striped && r.isOdd
                    ? (canvas, rect, pen) => pen.plane(
                        canvas,
                        Path()..addRect(rect.deflate(0.5)),
                        rule,
                        emitterY: rect.bottom,
                        farY: rect.top,
                        fill: theme.isDark ? 0.05 : 0.22,
                      )
                    : null,
                foreground: r < rows.length - 1
                    ? (canvas, rect, pen) =>
                          _rule(canvas, rect, pen, rule, header: false)
                    : null,
                child: Row(
                  children: [
                    for (final (i, child) in row.indexed)
                      cell(i, child, header: false),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length));
  }
}

// Plain-paint light behind and over [child], in its box.
class _LightFrame extends StatelessWidget {
  const _LightFrame({this.background, this.foreground, required this.child});

  final _Light? background;
  final _Light? foreground;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final back = background, front = foreground;
    return Stack(
      children: [
        if (back != null)
          Positioned.fill(
            child: IgnorePointer(child: HologramLightPaint(painter: back)),
          ),
        child,
        if (front != null)
          Positioned.fill(
            child: IgnorePointer(child: HologramLightPaint(painter: front)),
          ),
      ],
    );
  }
}

/// A column of a [HologramDataTable].
///
/// {@category Parts}
typedef HologramDataColumn<R> = RawDataColumn<R>;

/// Holds the rows, columns, sorting, filter, page and selection of a
/// [HologramDataTable].
///
/// {@category Parts}
typedef HologramDataTableController<R> = RawDataTableController<R>;

/// A table whose rows can be sorted, selected and opened.
///
/// A tap on a name in the header sorts by that column, and another one turns
/// the order round. Tab goes to the rows as a whole: the up and down arrow keys
/// move, Space selects and Enter opens. With a page size there are page numbers
/// below. In a narrow table each row becomes a block with its names and values
/// below each other.
///
/// ```dart
/// HologramDataTable<Task>(controller: tasks, cellBuilder: (context, task, column) => Text(task.field(column.id)))
/// ```
///
/// {@category Parts}
class HologramDataTable<R> extends StatelessWidget {
  /// A table for [controller].
  const HologramDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = false,
    this.onActivate,
    this.detailBuilder,
    this.sortedHint,
    this.style,
  });

  /// Holds the rows, columns, sorting, filter, page and selection. You create
  /// and dispose it.
  final HologramDataTableController<R> controller;

  /// Builds a cell.
  final Widget Function(
    BuildContext context,
    R row,
    HologramDataColumn<R> column,
  )
  cellBuilder;

  /// Whether a tap and Space select rows. Each row has a checkbox then.
  final bool selectable;

  /// Called with a row on Enter, or on a tap when rows can't be selected.
  final ValueChanged<R>? onActivate;

  /// Builds the details of a row, which open below it with the arrow at its
  /// start or the left and right arrow keys; null for a row without details.
  /// The [controller] knows which ones are open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// What a screen reader says after the name of the sorted column.
  final String Function(RawSortDirection direction)? sortedHint;

  /// Its style, over [HologramThemeData.dataTableStyle].
  ///
  /// Uses `sideColor` for the surface of a row and the lines, `foregroundColor`
  /// and `textStyle` for the cells, `padding` for the space in a cell,
  /// `borderRadius` and `mouseCursor`.
  final RawStyle? style;

  // A header name's width, its sort mark and room round it.
  double _nameWidth(BuildContext context, String label, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w + 24 + 16 + 24;
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.dataTableStyle], build);
    if (own != null) return own;
    final c = theme.colors;
    final layers = [style, theme.dataTableStyle];
    final rest = RawStyleOf(layers, const {});
    final rule = rest.sideColor ?? c.light;
    final names = theme.textTheme.caption;
    final body = theme.textTheme.body.merge(rest.textStyle);
    final radius = math.max(
      0.0,
      hologramRadiusOf(rest, theme.controlRadius) - 2,
    );
    final pad =
        rest.padding(Directionality.of(context)) ??
        theme.density.padding(
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        );
    const tick = 18.0;
    // The chevrons' column, at the rows' start: a finger's width.
    final chevrons = detailBuilder == null
        ? 0.0
        : RawTapTargets.of(context).touch.width;
    Widget chevron(RawDataRowDetails<R> row) => SizedBox(
      width: chevrons,
      child: switch (row.toggleExpanded) {
        null => null,
        final toggle => _RowChevron(isOpen: row.isExpanded, onTap: toggle),
      },
    );

    Widget mark(bool on, Set<WidgetState> states) => ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
        child: SizedBox.square(
          dimension: tick,
          child: HologramLightPaint(
            painter: (canvas, rect, pen) {
              final box = RRect.fromRectAndRadius(
                rect.deflate(1),
                Radius.circular(hologramCorner(theme, 4)),
              );
              if (on) {
                pen.plane(
                  canvas,
                  Path()..addRRect(box),
                  c.light,
                  emitterY: rect.bottom,
                  farY: rect.top,
                  fill: theme.isDark ? 0.35 : 0.55,
                  body: 0.8,
                  bloom: 0.6,
                );
                final r = rect.deflate(4.5);
                final rtl = Directionality.of(context) == TextDirection.rtl;
                double x(double f) =>
                    rtl ? r.right - r.width * f : r.left + r.width * f;
                pen.line(
                  canvas,
                  Path()
                    ..moveTo(x(0.05), r.top + r.height * 0.55)
                    ..lineTo(x(0.38), r.bottom - r.height * 0.08)
                    ..lineTo(x(0.95), r.top + r.height * 0.12),
                  c.isDark ? c.ink : c.onSolid,
                  width: 1.75,
                  cap: StrokeCap.round,
                );
              } else {
                pen.line(
                  canvas,
                  Path()..addRRect(box),
                  states.contains(WidgetState.disabled)
                      ? c.inkFaint
                      : c.inkMuted,
                  width: 1.25,
                  strength: 0.8,
                );
              }
            },
          ),
        ),
      ),
    );

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final columns = controller.columns;
          // Room for a cell's longest word too, which grows with the text.
          final word = MediaQuery.textScalerOf(context).scale(96);
          final least = [
            for (final column in columns)
              math.max(word, _nameWidth(context, column.label, names)),
          ];
          final need =
              least.fold<double>(0, (a, b) => a + b) +
              (selectable ? tick + 16 : 0) +
              chevrons;
          final stacked = box.hasBoundedWidth && need > box.maxWidth + 0.01;

          Widget cell(int i, Widget child) => Expanded(
            child: Padding(
              padding: pad,
              child: Align(
                alignment: columns[i].numeric
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: child,
              ),
            ),
          );

          final table = RawDataTable<R>(
            controller: controller,
            selectable: selectable,
            onActivate: onActivate,
            detailBuilder: detailBuilder,
            motion: theme.motion.travel,
            // A pane that builds down from its row, from the row's words on.
            detailRowBuilder: (context, row, detail, animation) =>
                SizeTransition(
                  sizeFactor: animation,
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      // Under blocks it needs the whole width.
                      start: stacked ? 0 : chevrons,
                      top: 4,
                      bottom: 8,
                    ),
                    child: HologramSurface(
                      radius: radius,
                      build: animation,
                      buildDown: true,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(
                          width: double.infinity,
                          child: DefaultTextStyle.merge(
                            style: body.copyWith(
                              color: rest.foregroundColor ?? c.ink,
                            ),
                            child: detail,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            sortedHint: sortedHint,
            mouseCursor: hologramCursor(layers),
            headerRowBuilder: (context, cells) => _LightFrame(
              foreground: (canvas, rect, pen) =>
                  _rule(canvas, rect, pen, rule, header: true),
              child: stacked
                  // Over blocks, only the names a press sorts by.
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 4,
                          children: [
                            for (final (i, cell) in cells.indexed)
                              if (columns[i].sortable) cell,
                          ],
                        ),
                      ),
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (chevrons > 0) SizedBox(width: chevrons),
                        if (selectable) const SizedBox(width: tick + 16),
                        for (final (i, cell) in cells.indexed)
                          Expanded(
                            child: Align(
                              alignment: columns[i].numeric
                                  ? AlignmentDirectional.centerEnd
                                  : AlignmentDirectional.centerStart,
                              child: cell,
                            ),
                          ),
                      ],
                    ),
            ),
            headerBuilder: (context, column, sort, states) {
              final words = Text(
                column.label,
                maxLines: 2,
                style: names.copyWith(color: sort != null ? c.ink : c.inkMuted),
              );
              if (!column.sortable) {
                return Padding(padding: pad, child: words);
              }
              final glyph = switch (sort) {
                RawSortDirection.ascending => RawGlyph.sortAscending,
                RawSortDirection.descending => RawGlyph.sortDescending,
                null => RawGlyph.sortable,
              };
              return ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: theme.density.height(40),
                ),
                child: HologramSurface(
                  kind: HologramSurfaceKind.quiet,
                  states: states,
                  radius: radius,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 6, 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: words),
                        const SizedBox(width: 4),
                        IconTheme.merge(
                          data: IconThemeData(
                            size: 16,
                            color: sort != null ? c.light : c.inkFaint,
                          ),
                          child: HologramTheme.glyph(context, glyph),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            cellBuilder: (context, row, column) => DefaultTextStyle.merge(
              style: body.copyWith(
                color: rest.foregroundColor ?? c.ink,
                fontFeatures: column.numeric
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
              child: cellBuilder(context, row, column),
            ),
            rowBuilder: (context, row, cells) {
              final look = RawStyleOf(layers, row.states);
              final states = {
                ...row.states,
                if (row.selected) WidgetState.selected,
              };
              final content = stacked
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (chevrons > 0)
                            SizedBox(height: 24, child: chevron(row)),
                          if (selectable) mark(row.selected, states),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final (i, cell) in cells.indexed)
                                    if (i == 0)
                                      DefaultTextStyle.merge(
                                        style: theme.textTheme.bodyStrong,
                                        child: cell,
                                      )
                                    else
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Wrap(
                                          alignment: WrapAlignment.spaceBetween,
                                          spacing: 12,
                                          children: [
                                            Text(
                                              columns[i].label,
                                              style: names.copyWith(
                                                color: c.inkMuted,
                                              ),
                                            ),
                                            cell,
                                          ],
                                        ),
                                      ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Row(
                      children: [
                        if (chevrons > 0) chevron(row),
                        if (selectable) mark(row.selected, states),
                        for (final (i, child) in cells.indexed) cell(i, child),
                      ],
                    );
              return Padding(
                padding: const EdgeInsets.only(top: 2),
                child: HologramSurface(
                  kind: HologramSurfaceKind.segment,
                  states: states,
                  color: look.sideColor,
                  effects: look.effects,
                  radius: radius,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: theme.density.height(44),
                    ),
                    child: content,
                  ),
                ),
              );
            },
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              table,
              if (controller.pageCount > 1) ...[
                const SizedBox(height: 10),
                Center(
                  child: HologramPagination(
                    page: controller.page,
                    pageCount: controller.pageCount,
                    onPageChanged: controller.goToPage,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder));
  }
}

// The chevron at a row's start, which turns down as the row opens: no light at
// rest. The row itself says whether it is open, and opens by the arrow keys.
class _RowChevron extends StatefulWidget {
  const _RowChevron({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  State<_RowChevron> createState() => _RowChevronState();
}

class _RowChevronState extends State<_RowChevron> {
  bool _pressed = false;

  void _press(bool pressed) => setState(() => _pressed = pressed);

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final turn = Directionality.of(context) == TextDirection.rtl ? -0.25 : 0.25;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: theme.density.height(44)),
            child: Center(
              child: HologramPointed(
                builder: (context, pointed) => HologramSurface(
                  kind: HologramSurfaceKind.quiet,
                  states: {
                    if (pointed) WidgetState.hovered,
                    if (_pressed) WidgetState.pressed,
                  },
                  radius: hologramCorner(theme, 6),
                  child: SizedBox.square(
                    dimension: 24,
                    child: AnimatedRotation(
                      turns: widget.isOpen ? turn : 0,
                      duration: RawMotion.durationOf(
                        theme.motion.state,
                        mode: RawMotionScope.of(context),
                      ),
                      curve: Curves.easeOutCubic,
                      child: IconTheme.merge(
                        data: IconThemeData(
                          color: theme.colors.inkMuted,
                          size: hologramGlyphSize(context, 16).clamp(16, 24),
                          applyTextScaling: false,
                        ),
                        child: HologramTheme.glyph(
                          context,
                          RawGlyph.chevronEnd,
                        ),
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

/// Holds the nodes of a [HologramTreeView], and which are open and selected.
///
/// {@category Parts}
typedef HologramTreeController<T extends Object> = RawTreeController<T>;

/// A tree of rows that open to show the ones inside, as folders do.
///
/// The up and down arrow keys move, the left and right ones close and open, and
/// Enter calls [onActivate]. A screen reader says the level of a row and its
/// position.
///
/// ```dart
/// HologramTreeView<Folder>(controller: folders, labelOf: (f) => f.name)
/// ```
///
/// {@category Parts}
class HologramTreeView<T extends Object> extends StatelessWidget {
  /// A tree for [controller].
  const HologramTreeView({
    super.key,
    required this.controller,
    required this.labelOf,
    this.leading,
    this.onActivate,
    this.levelHint,
    this.semanticLabel,
    this.style,
  });

  /// Holds the nodes, and which are open and selected.
  final HologramTreeController<T> controller;

  /// The text of a node.
  final String Function(T node) labelOf;

  /// An icon before the text of a node.
  final Widget? Function(BuildContext context, T node)? leading;

  /// Called with a node on Enter, or on a tap when it has no others inside.
  final ValueChanged<T>? onActivate;

  /// What a screen reader says for the level of a row and its position.
  final String Function(int level, int position, int count)? levelHint;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.treeViewStyle].
  ///
  /// Uses `sideColor` for the surface of a row and the lines at its start,
  /// `foregroundColor`, `textStyle`, `borderRadius` and `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.treeViewStyle], build);
    if (own != null) return own;
    final c = theme.colors;
    final layers = [style, theme.treeViewStyle];
    final rest = RawStyleOf(layers, const {});
    final radius = math.max(
      0.0,
      hologramRadiusOf(rest, theme.controlRadius) - 2,
    );
    const step = 20.0;
    const chevron = 28.0;
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      levelHint: levelHint,
      semanticLabel: semanticLabel,
      mouseCursor: hologramCursor(layers),
      rowBuilder: (context, item) {
        final look = RawStyleOf(layers, item.states);
        final states = {
          ...item.states,
          if (item.selected) WidgetState.selected,
        };
        final depth = item.row.depth;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final lead = leading?.call(context, item.row.node);
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Stack(
            children: [
              if (depth > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: HologramLightPaint(
                      painter: (canvas, rect, pen) {
                        // A guide for each level the row stands in.
                        for (var d = 0; d < depth; d++) {
                          final x = rtl
                              ? rect.right - (d * step + 14)
                              : rect.left + d * step + 14;
                          pen.line(
                            canvas,
                            Path()
                              ..moveTo(x, rect.top - 2)
                              ..lineTo(x, rect.bottom),
                            look.sideColor ?? c.light,
                            width: 1,
                            strength: 0.28,
                            cap: StrokeCap.butt,
                          );
                        }
                      },
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsetsDirectional.only(start: depth * step),
                child: HologramSurface(
                  kind: HologramSurfaceKind.segment,
                  states: states,
                  color: look.sideColor,
                  effects: look.effects,
                  radius: radius,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: theme.density.height(40),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: chevron,
                          child: item.hasChildren
                              ? GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  excludeFromSemantics: true,
                                  onTap: item.toggle,
                                  child: SizedBox(
                                    height: 40,
                                    child: AnimatedRotation(
                                      turns: item.expanded
                                          ? (rtl ? -0.25 : 0.25)
                                          : 0,
                                      duration: RawMotion.durationOf(
                                        theme.motion.state,
                                        mode: RawMotionScope.of(context),
                                      ),
                                      curve: Curves.easeOutCubic,
                                      child: IconTheme.merge(
                                        data: IconThemeData(
                                          size: 16,
                                          color: hologramWords(
                                            theme,
                                            item.states,
                                            c.inkMuted,
                                          ),
                                        ),
                                        child: HologramTheme.glyph(
                                          context,
                                          RawGlyph.chevronEnd,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        if (lead != null) ...[
                          IconTheme.merge(
                            data: IconThemeData(
                              size: 18,
                              color: item.selected ? c.light : c.inkMuted,
                            ),
                            child: lead,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: 12,
                              top: 8,
                              bottom: 8,
                            ),
                            child: Text(
                              labelOf(item.row.node),
                              style: theme.textTheme.body
                                  .merge(look.textStyle)
                                  .copyWith(
                                    color: hologramWords(
                                      theme,
                                      item.states,
                                      look.foregroundColor ?? c.ink,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The state of a [HologramTimelineEntry].
///
/// {@category Parts}
enum HologramTimelineStatus {
  /// Done: a filled dot and a whole line.
  done,

  /// Current: a bright dot with a ring.
  current,

  /// Not reached: an empty dot and a dashed line.
  upcoming,
}

/// An entry of a [HologramTimeline].
///
/// {@category Parts}
@immutable
class HologramTimelineEntry {
  /// An entry with a [title].
  const HologramTimelineEntry({
    required this.title,
    this.subtitle,
    this.time,
    this.status = HologramTimelineStatus.done,
    this.tone,
    this.child,
    this.mark,
  });

  /// The title.
  final String title;

  /// The text below the title.
  final String? subtitle;

  /// The time, at the end of the title, or below it when there is no room.
  final String? time;

  /// The state of the entry.
  final HologramTimelineStatus status;

  /// The status whose colour the dot has.
  final HologramTone? tone;

  /// More content below the text.
  final Widget? child;

  /// A small widget instead of the dot, 20 wide, such as a `HologramWorkMark`.
  final Widget? mark;
}

/// Events on a vertical line, with a dot for each.
///
/// The line is whole between the ones that are done, and dashed after the
/// current one.
///
/// ```dart
/// HologramTimeline(entries: const [
///   HologramTimelineEntry(title: 'Packed', time: '09:10'),
///   HologramTimelineEntry(title: 'On its way', status: HologramTimelineStatus.current),
///   HologramTimelineEntry(title: 'Delivered', status: HologramTimelineStatus.upcoming),
/// ])
/// ```
///
/// {@category Parts}
class HologramTimeline extends StatelessWidget {
  /// A timeline with [entries].
  const HologramTimeline({super.key, required this.entries, this.style});

  /// The entries, from first to last.
  final List<HologramTimelineEntry> entries;

  /// Its style, over [HologramThemeData.timelineStyle].
  ///
  /// Uses `sideColor` for the line and the dots, and `foregroundColor` and
  /// `textStyle` for the titles.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.timelineStyle], build);
    if (own != null) return own;
    final c = theme.colors;
    final look = RawStyleOf([style, theme.timelineStyle], const {});
    final beam = look.sideColor ?? c.light;
    final title = theme.textTheme.bodyStrong.merge(look.textStyle);
    final line =
        MediaQuery.textScalerOf(context).scale(title.fontSize ?? 15) *
        (title.height ?? 1.3);
    final nodeY = line / 2 + 2;
    final mark = MediaQuery.textScalerOf(context).scale(20);
    final rail = entries.any((e) => e.mark != null)
        ? math.max(28.0, mark + 8)
        : 28.0;
    return Semantics(
      role: SemanticsRole.list,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, entry) in entries.indexed)
            Semantics(
              role: SemanticsRole.listItem,
              container: true,
              child: Stack(
                children: [
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: rail,
                    child: HologramLightPaint(
                      painter: (canvas, rect, pen) {
                        final x = rect.center.dx;
                        final node = Offset(x, rect.top + nodeY);
                        final clear = entry.mark == null ? 9 : mark / 2 + 3;
                        void run(double from, double to, bool whole) {
                          if (to - from < 1) return;
                          if (whole) {
                            pen.line(
                              canvas,
                              Path()
                                ..moveTo(x, from)
                                ..lineTo(x, to),
                              beam,
                              width: 2,
                              strength: 0.85,
                              cap: StrokeCap.butt,
                            );
                          } else {
                            final dashes = Path();
                            for (var y = from; y < to; y += 7) {
                              dashes
                                ..moveTo(x, y)
                                ..lineTo(x, math.min(to, y + 3.5));
                            }
                            pen.line(
                              canvas,
                              dashes,
                              c.inkMuted,
                              width: 1.5,
                              strength: 0.55,
                              cap: StrokeCap.butt,
                            );
                          }
                        }

                        if (i > 0) {
                          run(
                            rect.top,
                            node.dy - clear,
                            entry.status != HologramTimelineStatus.upcoming,
                          );
                        }
                        if (i < entries.length - 1) {
                          run(
                            node.dy + clear,
                            rect.bottom,
                            entries[i + 1].status !=
                                HologramTimelineStatus.upcoming,
                          );
                        }
                        if (entry.mark != null) return;
                        final ink = entry.tone == null
                            ? beam
                            : c.toneLight(entry.tone);
                        switch (entry.status) {
                          case HologramTimelineStatus.done:
                            pen.dot(canvas, node, ink, radius: 4.5);
                          case HologramTimelineStatus.current:
                            pen.line(
                              canvas,
                              Path()..addOval(
                                Rect.fromCircle(center: node, radius: 8.5),
                              ),
                              ink,
                              width: 1.5,
                              strength: 0.7,
                            );
                            pen.dot(canvas, node, ink, radius: 4.5, hot: true);
                          case HologramTimelineStatus.upcoming:
                            pen.line(
                              canvas,
                              Path()..addOval(
                                Rect.fromCircle(center: node, radius: 5),
                              ),
                              c.inkMuted,
                              width: 1.5,
                              strength: 0.7,
                            );
                        }
                      },
                    ),
                  ),
                  if (entry.mark case final own?)
                    PositionedDirectional(
                      start: (rail - mark) / 2,
                      top: math.max(0, nodeY - mark / 2),
                      child: own,
                    ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: rail + 10,
                      bottom: i < entries.length - 1 ? 18 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // The time at the title's end while both fit on its
                        // line, else on a line of its own under it.
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          children: [
                            Text(
                              entry.title,
                              style: title.copyWith(
                                color:
                                    entry.status ==
                                        HologramTimelineStatus.upcoming
                                    ? c.inkMuted
                                    : look.foregroundColor ?? c.ink,
                              ),
                            ),
                            if (entry.time case final time?)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  time,
                                  style: theme.textTheme.caption.copyWith(
                                    color: c.inkMuted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (entry.subtitle case final subtitle?)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              subtitle,
                              style: theme.textTheme.caption.copyWith(
                                color: c.inkMuted,
                              ),
                            ),
                          ),
                        if (entry.child case final more?)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: more,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A list whose items can be put in another order.
///
/// Drag the handle at the end of an item, or hold the item and drag it. With
/// the keyboard, Alt with the up or down arrow key moves the item whose handle
/// has the focus. A screen reader has actions for it and says the new position.
///
/// ```dart
/// HologramReorderableList<Stop>(items: stops, labelOf: (s) => s.name, onReorder: (from, to) => setState(() => stops.insert(to, stops.removeAt(from))))
/// ```
///
/// {@category Parts}
class HologramReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items] to put in order.
  const HologramReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.longPressToDrag = true,
    this.shrinkWrap = false,
    this.controller,
    this.padding,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Called when an item was moved, with its old and its new index, both
  /// counted before the move.
  final void Function(int from, int to) onReorder;

  /// The text of an item, also for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of an item; null shows its text.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// What identifies an item while it moves; null uses the item itself.
  final Object Function(T item)? keyOf;

  /// Whether holding an item and dragging moves it too.
  final bool longPressToDrag;

  /// Whether the list is as high as its items, to use it inside another scroll
  /// view.
  final bool shrinkWrap;

  /// The scroll controller; null creates one.
  final ScrollController? controller;

  /// The space round the items.
  final EdgeInsetsGeometry? padding;

  /// Its style, over [HologramThemeData.reorderableListStyle].
  ///
  /// Uses `sideColor` for the surface of an item, `foregroundColor`,
  /// `textStyle`, `borderRadius` and `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.reorderableListStyle];
    final rest = RawStyleOf(layers, const {});
    final radius = hologramRadiusOf(rest, theme.controlRadius);
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      longPressToDrag: longPressToDrag,
      shrinkWrap: shrinkWrap,
      controller: controller,
      padding: padding,
      mouseCursor: hologramCursor(layers),
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) => HologramSurface(
          kind: HologramSurfaceKind.float,
          effects: rest.effects,
          radius: radius,
          child: child,
        ),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: HologramSurface(
          kind: HologramSurfaceKind.segment,
          color: rest.sideColor,
          effects: rest.effects,
          radius: radius,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: theme.density.height(48)),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 14,
                      top: 10,
                      bottom: 10,
                    ),
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.body
                          .merge(rest.textStyle)
                          .copyWith(color: rest.foregroundColor ?? c.ink),
                      child:
                          itemBuilder?.call(context, item) ??
                          Text(labelOf(item)),
                    ),
                  ),
                ),
                reorder.buildHandle(
                  (context, states, _) => SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: HologramSurface(
                        kind: HologramSurfaceKind.quiet,
                        states: states,
                        effects: rest.effects,
                        radius: math.max(0, radius - 4),
                        child: SizedBox.square(
                          dimension: 32,
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: 18,
                              color:
                                  states.contains(WidgetState.focused) ||
                                      states.contains(WidgetState.pressed)
                                  ? c.light
                                  : c.inkMuted,
                            ),
                            child: HologramTheme.glyph(
                              context,
                              RawGlyph.dragHandle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An action of a [HologramSwipeActions].
///
/// {@category Parts}
typedef HologramSwipeAction = RawSwipeAction;

/// A row with buttons behind it that a swipe shows: [startActions] at the start
/// and [endActions] at the end.
///
/// With [fullSwipe] a long swipe runs the outermost action. A screen reader
/// offers each one as an action of the row.
///
/// ```dart
/// HologramSwipeActions(endActions: [HologramSwipeAction(label: 'Archive', onPressed: archive)], child: HologramListRow(title: Text(note.title)))
/// ```
///
/// {@category Parts}
class HologramSwipeActions extends StatelessWidget {
  /// A row with buttons behind [child].
  const HologramSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.actionExtent = 84,
    this.fullSwipe = false,
    this.onOpenChanged,
    this.controller,
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions at the start.
  final List<HologramSwipeAction> startActions;

  /// The actions at the end.
  final List<HologramSwipeAction> endActions;

  /// The width of each button.
  final double actionExtent;

  /// Whether a long swipe runs the outermost action.
  final bool fullSwipe;

  /// Called with true when the row opens and with false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Opens and closes the row from code.
  final RawSwipeActionsController? controller;

  /// The style of the buttons, over [HologramThemeData.swipeActionsStyle].
  ///
  /// Uses `sideColor` for the surface, `foregroundColor`, `textStyle`,
  /// `borderRadius` and `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.swipeActionsStyle];
    final rest = RawStyleOf(layers, const {});
    final radius = math.max(
      0.0,
      hologramRadiusOf(rest, theme.controlRadius) - 2,
    );
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      actionExtent: actionExtent,
      fullSwipe: fullSwipe,
      onOpenChanged: onOpenChanged,
      controller: controller,
      motion: theme.motion.travel,
      mouseCursor: hologramCursor(layers),
      actionBuilder: (context, action, details) {
        final look = RawStyleOf(layers, details.states);
        final tone = action.isDestructiveAction ? HologramTone.danger : null;
        final ink = look.foregroundColor ?? c.onSolid;
        return Padding(
          padding: const EdgeInsets.all(3),
          child: HologramSurface(
            kind: HologramSurfaceKind.primary,
            tone: tone,
            states: {...details.states, if (details.armed) WidgetState.pressed},
            color: look.sideColor,
            effects: look.effects,
            radius: radius,
            child: SizedBox.expand(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (action.leading case final lead?) ...[
                        IconTheme.merge(
                          data: IconThemeData(size: 18, color: ink),
                          child: lead,
                        ),
                        const SizedBox(height: 2),
                      ],
                      DefaultTextStyle.merge(
                        style: theme.textTheme.label
                            .merge(look.textStyle)
                            .copyWith(color: ink),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        child: action.labelWidget ?? Text(action.label),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}
