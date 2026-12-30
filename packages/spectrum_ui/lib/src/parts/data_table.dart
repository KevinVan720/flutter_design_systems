import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'table.dart';

/// A column of a [SpectrumDataTable].
///
/// {@category Data}
typedef SpectrumDataColumn<R> = RawDataColumn<R>;

/// The rows of a [SpectrumDataTable], their order, the selected ones and the
/// page that is shown.
///
/// {@category Data}
typedef SpectrumDataTableController<R> = RawDataTableController<R>;

/// A table whose rows can be sorted, selected and shown in pages.
///
/// The arrow keys move between the rows and Space selects one. With
/// [detailBuilder] a row can open to show more.
///
/// For a table without all this, use a [SpectrumTable].
///
/// ```dart
/// SpectrumDataTable<Project>(
///   controller: projects,
///   cellBuilder: (context, project, column) => switch (column.id) {
///     'name' => Text(project.name),
///     _ => Text('${project.hours}'),
///   },
/// )
/// ```
///
/// {@category Data}
class SpectrumDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const SpectrumDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.flexOf,
    this.density = SpectrumTableDensity.regular,
    this.quiet = false,
    this.selectAllLabel,
    this.style,
  });

  /// The rows and the columns.
  final SpectrumDataTableController<R> controller;

  /// Builds a cell.
  final Widget Function(
    BuildContext context,
    R row,
    SpectrumDataColumn<R> column,
  )
  cellBuilder;

  /// Whether rows can be selected. Each row then has a checkbox.
  final bool selectable;

  /// Called when a row is opened: with a double click or Enter, or with one
  /// press when the rows aren't [selectable].
  final ValueChanged<R>? onActivate;

  /// Builds what a row shows when it is open; null for a row that can't be
  /// opened. The [controller] knows which rows are open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// The share of the width of a column; the same for all when null.
  final int Function(SpectrumDataColumn<R> column)? flexOf;

  /// The height of the rows.
  final SpectrumTableDensity density;

  /// Whether it has no border at the sides.
  final bool quiet;

  /// The name of the checkbox for all rows, for a screen reader; "Select all"
  /// in the app's language when null.
  final String? selectAllLabel;

  /// Its style, over [SpectrumThemeData.tableStyle]. `foregroundColor` and
  /// `textStyle` don't change the titles of the columns. `padding` is that of a
  /// cell.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).tableStyle];
    final part = SpectrumPart(context, layers, const {});
    final c = part.colors;
    final head = spectrumWeight(part.words, 700);
    final line = BorderSide(color: c.gray[300]);
    // Tab goes through the box and the headings, then the rows.
    Widget table(double? inView) => FocusTraversalGroup(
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
            duration: Duration(milliseconds: 200),
            curve: spectrumEase,
          ),
          detailRowBuilder: (context, row, detail, animation) =>
              _detail(part, line, detail, animation),
          mouseCursor: SpectrumPart.cursor(layers),
          headerRowBuilder: (context, cells) => DecoratedBox(
            decoration: BoxDecoration(
              color: c.gray[75],
              border: Border(top: quiet ? line : BorderSide.none, bottom: line),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: part.px(32)),
              child: Row(
                children: [
                  if (detailBuilder != null) SizedBox(width: part.px(_arrow)),
                  if (selectable)
                    SizedBox(
                      width: part.px(_box),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 8),
                        child: Center(
                          child: SpectrumCheckbox(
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
                    ),
                  Expanded(child: _across(cells)),
                ],
              ),
            ),
          ),
          headerBuilder: (context, column, sort, states) => _heading(
            SpectrumPart(context, layers, states),
            column,
            sort,
            head,
          ),
          cellBuilder: (context, row, column) => Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            ),
            child: Align(
              alignment: column.numeric
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: Builder(
                builder: (context) => DefaultTextStyle.merge(
                  style: TextStyle(
                    fontFeatures: column.numeric
                        ? const [FontFeature.tabularFigures()]
                        : null,
                  ),
                  textAlign: column.numeric ? TextAlign.end : TextAlign.start,
                  child: cellBuilder(context, row, column),
                ),
              ),
            ),
          ),
          rowBuilder: (context, row, cells) => _row(
            SpectrumPart(context, layers, {
              ...row.states,
              if (row.selected) WidgetState.selected,
            }),
            row,
            cells,
            line,
          ),
        ),
      ),
    );
    return SpectrumTableFrame(
      part: part,
      quiet: quiet,
      child: LayoutBuilder(
        builder: (context, box) {
          final least = _least(context, part, head);
          if (box.maxWidth >= least) return table(null);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: least, child: table(box.maxWidth)),
          );
        },
      ),
    );
  }

  static const double _box = 40, _arrow = 32;

  int _flex(SpectrumDataColumn<R> column) => flexOf?.call(column) ?? 1;

  // The least width at which every column has room for its heading, and for a
  // word or two under it.
  double _least(BuildContext context, SpectrumPart part, TextStyle head) {
    final scaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      textDirection: part.direction,
      textScaler: scaler,
      maxLines: 1,
    );
    final all = controller.columns.fold(0, (sum, c) => sum + _flex(c));
    var least = 0.0;
    for (final column in controller.columns) {
      painter
        ..text = TextSpan(text: column.label, style: head)
        ..layout();
      final words = painter.width + 33 + (column.sortable ? part.px(24) : 0);
      final need = math.max(words, scaler.scale(84));
      least = math.max(least, need * all / _flex(column));
    }
    painter.dispose();
    return least +
        (selectable ? part.px(_box) : 0) +
        (detailBuilder == null ? 0 : part.px(_arrow));
  }

  Widget _across(List<Widget> cells) => Row(
    children: [
      for (final (i, column) in controller.columns.indexed)
        Expanded(flex: _flex(column), child: cells[i]),
    ],
  );

  Widget _row(
    SpectrumPart part,
    RawDataRowDetails<R> row,
    List<Widget> cells,
    BorderSide line,
  ) {
    final c = part.colors;
    final ink = part.ink(
      part.isSelected
          ? part.inkOwn
          : part.isActive
          ? c.body
          : c.subdued,
    );
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(border: Border(bottom: line)),
      child: SpectrumSurface(
        fades: false,
        face: SpectrumFace(
          fill: part.look.backgroundColor ?? spectrumRowFill(part),
          radius: 0,
          focus: part.isFocused,
          focusGap: -2,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.look.minimumSize?.height ?? part.px(density.height),
          ),
          child: SpectrumWords(
            style: part.text(part.words, ink),
            icon: part.iconInk(ink),
            iconSize: part.look.iconSize ?? part.line,
            child: Row(
              children: [
                if (detailBuilder != null)
                  SizedBox(
                    width: part.px(_arrow),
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
                    width: part.px(_box),
                    // The row says that it is chosen, and takes the press: its
                    // box is for the eye.
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: Center(
                        child: ExcludeSemantics(
                          child: spectrumCheckFace(
                            part.still,
                            value: part.isSelected,
                            emphasized: false,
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
  }

  Widget _detail(
    SpectrumPart part,
    BorderSide line,
    Widget detail,
    Animation<double> animation,
  ) => SizeTransition(
    sizeFactor: animation,
    alignment: Alignment.topCenter,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: part.colors.layer1,
        border: Border(bottom: line),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          part.px(_arrow) + (selectable ? part.px(_box) : 0) + 16,
          12,
          16,
          16,
        ),
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle(
            style: part.text(part.words, part.ink(part.colors.body)),
            child: detail,
          ),
        ),
      ),
    ),
  );

  Widget _heading(
    SpectrumPart part,
    SpectrumDataColumn<R> column,
    RawSortDirection? sort,
    TextStyle head,
  ) {
    final c = part.colors;
    final ink = part.isActive ? c.heading : c.body;
    return SpectrumSurface(
      face: SpectrumFace(
        fill: c.gray[75].withValues(alpha: 0),
        radius: 0,
        focus: part.isFocused,
        focusGap: -2,
      ),
      child: Container(
        // As high as the row, so that a press anywhere in it sorts.
        constraints: BoxConstraints(minHeight: part.px(32)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Align(
          alignment: column.numeric
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: SpectrumWords(
            style: head.copyWith(color: ink),
            icon: ink,
            iconSize: part.px(16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (sort != null)
                  SpectrumIcon(
                    sort == RawSortDirection.ascending
                        ? SpectrumIcons.sortUp
                        : SpectrumIcons.sortDown,
                  ),
                Flexible(child: column.labelWidget ?? Text(column.label)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder))
      ..add(FlagProperty('quiet', value: quiet, ifTrue: 'quiet'))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The arrow at a row's start, which turns down as the row opens. The row says
// whether it is open, and opens by the arrow keys.
class _RowArrow extends StatelessWidget {
  const _RowArrow({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {});
    final rtl = part.direction == TextDirection.rtl;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: part.height,
            child: Center(
              child: AnimatedRotation(
                turns: isOpen ? (rtl ? -0.25 : 0.25) : 0,
                duration: rawReduceMotionOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 150),
                curve: spectrumEase,
                child: Transform.flip(
                  flipX: rtl,
                  child: SpectrumMark(
                    SpectrumMarks.chevron100,
                    width: part.px(10),
                    color: part.colors.subdued,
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
