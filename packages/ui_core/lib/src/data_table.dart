/// A data table, headless: the model ([RawDataTableController]: filter,
/// sort, select, paginate) and a body ([RawDataTable]) whose rows take
/// one tab stop (Up and Down move between them, Home and End to the ends,
/// Space or a press selects, Shift with either selects a run, Ctrl or Cmd
/// with A selects the page, Enter opens a row) and whose headers sort on a press.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'disclosure.dart';
import 'internal/in_view.dart';
import 'internal/key_owner.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';
import 'pressable_heading.dart';

/// Which way a column sorts.
///
/// {@category Data display}
enum RawSortDirection {
  /// Smallest first.
  ascending,

  /// Largest first.
  descending,
}

/// A column of a [RawDataTableController].
///
/// {@category Data display}
@immutable
class RawDataColumn<R> {
  /// A column [id], headed [label]; [sortKey] makes it sortable.
  const RawDataColumn({
    required this.id,
    required this.label,
    this.sortKey,
    this.numeric = false,
    this.labelWidget,
  });

  /// The key that names it to the controller's sorting
  /// ([RawDataTableController.sortBy], [RawDataTableController.sortColumn]).
  final String id;

  /// Its heading.
  final String label;

  /// What the design system paints in place of [label]; null: [label]. [label]
  /// stays its name and what a screen reader reads as the heading.
  final Widget? labelWidget;

  /// What a row sorts by in this column; null: it does not sort.
  final Comparable<Object?> Function(R row)? sortKey;

  /// Whether it holds numbers (the design system aligns them to the end).
  final bool numeric;

  /// Whether a press on its header sorts it.
  bool get sortable => sortKey != null;
}

/// A page's selection, for its select-all checkbox.
///
/// {@category Data display}
enum RawDataTableSelection {
  /// No row on the page is selected.
  none,

  /// Some are.
  some,

  /// All are.
  all,
}

/// A table's data and its view of it: the filter, the sort, the selection
/// and the page.
///
/// The caller makes it (a State's field, say), keeps it across rebuilds
/// and disposes it; a widget it is given to only listens to it.
///
/// ```dart
/// RawDataTableController<String>(
///   rows: const ['a', 'b'],
///   columns: [
///     RawDataColumn<String>(id: 'name', label: 'Name', sortKey: (row) => row),
///   ],
/// )
/// ```
///
/// {@category Data display}
class RawDataTableController<R> extends ChangeNotifier {
  /// A table of [rows] in [columns]. [rowKey] tells rows apart across
  /// replacements of the data (the row itself by default), so an edited copy
  /// of a row keeps its place, its selection and the state of its cells;
  /// [pageSize] null shows every row.
  RawDataTableController({
    required List<R> rows,
    required this.columns,
    Object Function(R row)? rowKey,
    int? pageSize,
    this.filter,
    this.cycleToUnsorted = true,
  }) : _rows = List.of(rows),
       _key = rowKey ?? ((R row) => row as Object),
       _perPage = pageSize;

  /// The columns, in order.
  final List<RawDataColumn<R>> columns;

  /// Whether [query] keeps a row; null: every row is kept.
  final bool Function(R row, String query)? filter;

  /// Whether a third press on a sorted column's header unsorts it (else it
  /// flips between ascending and descending).
  final bool cycleToUnsorted;

  final Object Function(R row) _key;
  List<R> _rows;
  int? _perPage;
  int _page = 0;
  String _query = '';
  String? _sortColumn;
  RawSortDirection _direction = RawSortDirection.ascending;
  final Set<Object> _selected = {};
  final Set<Object> _expanded = {};
  Object? _anchor;
  List<R>? _view;

  /// Every row, unfiltered and unsorted.
  List<R> get rows => List.unmodifiable(_rows);

  /// Replaces the data; selected rows that remain stay selected, and open
  /// ones open.
  set rows(List<R> rows) {
    _rows = List.of(rows);
    final keys = {for (final r in _rows) _key(r)};
    _selected.retainWhere(keys.contains);
    _expanded.retainWhere(keys.contains);
    _changed(keepPage: true);
  }

  /// The filter's query.
  String get query => _query;

  /// Filters by [query], back to the first page.
  set query(String query) {
    if (query == _query) return;
    _query = query;
    _changed();
  }

  /// The sorted column's id, or null.
  String? get sortColumn => _sortColumn;

  /// Which way it sorts.
  RawSortDirection get sortDirection => _direction;

  /// The sort of the column [id]: its direction, or null while it is not
  /// the sorted column.
  RawSortDirection? sortOf(String id) => id == _sortColumn ? _direction : null;

  /// A header's press: sorts by the column [id] ascending, then descending,
  /// then (with [cycleToUnsorted]) not at all. Equal rows keep their order.
  void sort(String id) {
    final column = columns.firstWhere((c) => c.id == id);
    if (!column.sortable) return;
    if (_sortColumn != id) {
      _sortColumn = id;
      _direction = RawSortDirection.ascending;
    } else if (_direction == RawSortDirection.ascending) {
      _direction = RawSortDirection.descending;
    } else if (cycleToUnsorted) {
      _sortColumn = null;
      _direction = RawSortDirection.ascending;
    } else {
      _direction = RawSortDirection.ascending;
    }
    _changed();
  }

  /// Sorts by [id] in [direction] (null [id]: unsorted).
  void sortBy(
    String? id, [
    RawSortDirection direction = RawSortDirection.ascending,
  ]) {
    _sortColumn = id;
    _direction = direction;
    _changed();
  }

  /// The rows the filter keeps, sorted: every page.
  List<R> get filteredRows {
    final cached = _view;
    if (cached != null) return cached;
    final f = filter;
    final kept = [
      for (final r in _rows)
        if (_query.isEmpty || f == null || f(r, _query)) r,
    ];
    final id = _sortColumn;
    if (id != null) {
      final key = columns.firstWhere((c) => c.id == id).sortKey!;
      final order = {for (var i = 0; i < kept.length; i++) _key(kept[i]): i};
      final sign = _direction == RawSortDirection.ascending ? 1 : -1;
      kept.sort((a, b) {
        final c = _compare(key(a), key(b)) * sign;
        return c != 0 ? c : order[_key(a)]!.compareTo(order[_key(b)]!);
      });
    }
    return _view = List.unmodifiable(kept);
  }

  static int _compare(Comparable<Object?>? a, Comparable<Object?>? b) {
    if (a == null) return b == null ? 0 : 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  /// Rows per page, or null for one page of all.
  int? get pageSize => _perPage;

  /// Changes the page size, keeping the first row shown on screen.
  set pageSize(int? size) {
    final first = _page * (_perPage ?? 0);
    _perPage = size;
    _page = size == null ? 0 : first ~/ size;
    _changed(keepPage: true);
  }

  /// The page shown, from 0.
  int get page => _page;

  /// How many pages there are (at least 1).
  int get pageCount {
    final size = _perPage;
    if (size == null || filteredRows.isEmpty) return 1;
    return (filteredRows.length + size - 1) ~/ size;
  }

  /// Shows page [page] (clamped).
  void goToPage(int page) {
    final p = page.clamp(0, pageCount - 1);
    if (p == _page) return;
    _page = p;
    notifyListeners();
  }

  /// The rows on the shown page.
  List<R> get pageRows {
    final size = _perPage;
    if (size == null) return filteredRows;
    final start = _page * size;
    if (start >= filteredRows.length) return const [];
    return filteredRows.sublist(
      start,
      (start + size).clamp(0, filteredRows.length),
    );
  }

  /// Whether [row] is selected.
  bool isSelected(R row) => _selected.contains(_key(row));

  /// The selected rows, in the view's order (filtered-out ones last).
  List<R> get selectedRows {
    final shown = [
      for (final r in filteredRows)
        if (isSelected(r)) r,
    ];
    final hidden = [
      for (final r in _rows)
        if (isSelected(r) && !shown.contains(r)) r,
    ];
    return [...shown, ...hidden];
  }

  /// How many rows are selected.
  int get selectedCount => _selected.length;

  /// Toggles [row]; with [extend] (Shift) selects every row of the view
  /// from the last toggled row to this one.
  void toggle(R row, {bool extend = false}) {
    final key = _key(row);
    final anchor = _anchor;
    if (extend && anchor != null) {
      final keys = [for (final r in filteredRows) _key(r)];
      final a = keys.indexOf(anchor);
      final b = keys.indexOf(key);
      if (a >= 0 && b >= 0) {
        final lo = a < b ? a : b;
        final hi = a < b ? b : a;
        _selected.addAll(keys.sublist(lo, hi + 1));
        notifyListeners();
        return;
      }
    }
    if (!_selected.remove(key)) _selected.add(key);
    _anchor = key;
    notifyListeners();
  }

  /// The shown page's selection, for its select-all box.
  RawDataTableSelection get pageSelection {
    final page = pageRows;
    final n = page.where(isSelected).length;
    if (n == 0) return RawDataTableSelection.none;
    return n == page.length
        ? RawDataTableSelection.all
        : RawDataTableSelection.some;
  }

  /// The select-all box's press: clears the page when all of it is
  /// selected, else selects all of it.
  void togglePage() {
    final keys = [for (final r in pageRows) _key(r)];
    if (pageSelection == RawDataTableSelection.all) {
      _selected.removeAll(keys);
    } else {
      _selected.addAll(keys);
    }
    notifyListeners();
  }

  /// Selects every row the filter keeps, on every page.
  void selectAll() {
    _selected.addAll([for (final r in filteredRows) _key(r)]);
    notifyListeners();
  }

  /// Clears the selection.
  void clearSelection() {
    _selected.clear();
    _anchor = null;
    notifyListeners();
  }

  /// Whether [row] is open: what [RawDataTable.detailBuilder] gives for it
  /// stands below it. Sorting, filtering and turning the page keep it.
  bool isExpanded(R row) => _expanded.contains(_key(row));

  /// Opens [row], or shuts it.
  void toggleExpanded(R row) {
    final key = _key(row);
    if (!_expanded.remove(key)) _expanded.add(key);
    notifyListeners();
  }

  /// Opens every row, on every page.
  void expandAll() {
    _expanded.addAll([for (final r in _rows) _key(r)]);
    notifyListeners();
  }

  /// Shuts every row.
  void collapseAll() {
    _expanded.clear();
    notifyListeners();
  }

  void _changed({bool keepPage = false}) {
    _view = null;
    _page = keepPage ? _page.clamp(0, pageCount - 1) : 0;
    notifyListeners();
  }
}

/// One row, as [RawDataTable.rowBuilder] gets it.
///
/// {@category Data display}
@immutable
class RawDataRowDetails<R> {
  /// A row; the table makes these.
  const RawDataRowDetails({
    required this.row,
    required this.index,
    required this.selected,
    required this.states,
    required this.toggle,
    this.isExpanded = false,
    this.toggleExpanded,
  });

  /// The row's data.
  final R row;

  /// Its place on the page.
  final int index;

  /// Whether it is selected.
  final bool selected;

  /// Its pressable states ([WidgetState.focused] while the keyboard is on
  /// it, hovered, pressed, selected).
  final Set<WidgetState> states;

  /// Toggles its selection: for its own checkbox.
  final VoidCallback toggle;

  /// Whether it is open, its detail below it.
  final bool isExpanded;

  /// Opens or shuts it: for the arrow at its start. Null: there is nothing
  /// inside ([RawDataTable.detailBuilder]), and it has no arrow.
  final VoidCallback? toggleExpanded;
}

/// A sortable header, as [RawDataTable.headerBuilder] gets it.
///
/// {@category Data display}
typedef RawDataTableHeaderBuilder<R> = Widget Function(
  BuildContext context,
  RawDataColumn<R> column,
  RawSortDirection? sort,
  Set<WidgetState> states,
);

/// Paints what is inside an open row, [detail], over the table's whole width
/// below it. [animation] goes from 0 to 1 as it opens and back as it shuts.
///
/// {@category Data display}
typedef RawDataTableDetailRowBuilder<R> = Widget Function(
  BuildContext context,
  RawDataRowDetails<R> row,
  Widget detail,
  Animation<double> animation,
);

/// The rows of a [RawDataTableController]'s page under a header row, with one
/// tab stop for the rows. The design system paints the header cells, the cells,
/// and each row around its cells.
///
/// It is as tall as its rows, as Flutter's `DataTable`: in less height, put it
/// in a scroll view.
///
/// ## Rows that open
///
/// With [detailBuilder] a row has something inside: an arrow the design system
/// paints at its start ([RawDataRowDetails.toggleExpanded]) opens it below the
/// row. The arrow key towards the reading end opens the row the keyboard is on,
/// the one towards the start shuts it. A press on the row does what it does
/// without: it opens the row only where it would do nothing. A screen reader
/// hears whether a row is open and has an action for it.
///
/// ```dart
/// RawDataTable<String>(
///   controller: controller,
///   headerBuilder: (context, column, sort, states) => Text(column.label),
///   cellBuilder: (context, row, column) => Text(row),
///   rowBuilder: (context, row, cells) => Row(children: cells),
/// )
/// ```
///
/// {@category Data display}
class RawDataTable<R> extends StatefulWidget {
  /// The table of [controller].
  const RawDataTable({
    super.key,
    required this.controller,
    required this.headerBuilder,
    required this.cellBuilder,
    required this.rowBuilder,
    this.headerRowBuilder,
    this.selectable = true,
    this.onActivate,
    this.sortedHint,
    this.mouseCursor,
    this.detailBuilder,
    this.detailRowBuilder,
    this.viewportWidth,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 500),
  });

  /// The model: the rows, the columns and the table's view of them.
  /// The caller makes it, keeps it across
  /// rebuilds and disposes it.
  final RawDataTableController<R> controller;

  /// The cursor over a row and a header that sorts; a [WidgetStateMouseCursor] resolves per state.
  /// Null: a click cursor over what presses, the one under it over what does not.
  final MouseCursor? mouseCursor;

  /// Paints a header cell.
  final RawDataTableHeaderBuilder<R> headerBuilder;

  /// Paints a cell.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// Paints a row around its cells.
  final Widget Function(
    BuildContext context,
    RawDataRowDetails<R> row,
    List<Widget> cells,
  )
  rowBuilder;

  /// Paints the header row around its cells; null puts them in a row of
  /// equal shares.
  final Widget Function(BuildContext context, List<Widget> cells)?
  headerRowBuilder;

  /// Whether a press and Space select rows. A selectable row exposes its
  /// checked state, including when the design system supplies a checkbox in a
  /// cell.
  final bool selectable;

  /// A row's Enter, or its press when the table does not select.
  final ValueChanged<R>? onActivate;

  /// What a screen reader hears after a sorted header's label; null:
  /// [RawWidgetsLocalizations.dataTableSortedHint].
  final String Function(RawSortDirection direction)? sortedHint;

  /// What is inside a row; null for a row with nothing inside. Asked for every
  /// row on the page, shown while the row is open: work it does goes in its own
  /// state.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Paints what is inside an open row; null: it grows and shrinks in height.
  final RawDataTableDetailRowBuilder<R>? detailRowBuilder;

  /// How wide the table's place is where its columns are wider than that and
  /// scroll in it sideways. What is inside a row is then this wide and stays in
  /// view. Null: it is as wide as the table.
  final double? viewportWidth;

  /// How a row opens and shuts.
  final RawMotion motion;

  @override
  State<RawDataTable<R>> createState() => _RawDataTableState<R>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        DiagnosticsProperty<RawDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDataTableHeaderBuilder<R>>.has(
          'headerBuilder',
          headerBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, R row, RawDataColumn<R> column)
        >.has('cellBuilder', cellBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawDataRowDetails<R> row,
            List<Widget> cells,
          )
        >.has('rowBuilder', rowBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Widget> cells)
        >.has('headerRowBuilder', headerRowBuilder),
      )
      ..add(
        FlagProperty(
          'selectable',
          value: selectable,
          ifFalse: 'selectable: false',
          defaultValue: true,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate))
      ..add(
        ObjectFlagProperty<String Function(RawSortDirection direction)>.has(
          'sortedHint',
          sortedHint,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDataTableDetailRowBuilder<R>>.has(
          'detailRowBuilder',
          detailRowBuilder,
        ),
      )
      ..add(DoubleProperty('viewportWidth', viewportWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: const RawMotion.spring(dampingRatio: 1, stiffness: 500),
        ),
      );
  }
}

class _SelectPageIntent extends Intent {
  const _SelectPageIntent();
}

class _OpenRowIntent extends Intent {
  const _OpenRowIntent();
}

// Ctrl+A or Command+A on a row: selects the page. In a row's detail the keys
// are the detail's own, a text field's there.
class _SelectPageAction extends Action<_SelectPageIntent> {
  _SelectPageAction({required this.select, required this.applies});

  final VoidCallback select;
  final bool Function() applies;

  @override
  bool isEnabled(_SelectPageIntent intent) => applies();

  @override
  void invoke(_SelectPageIntent intent) => select();
}

class _RawDataTableState<R> extends State<RawDataTable<R>> {
  final List<FocusNode> _nodes = [];
  int _current = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(RawDataTable<R> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  void _syncNodes(int count) {
    while (_nodes.length < count) {
      _nodes.add(FocusNode(debugLabel: 'RawDataTable row ${_nodes.length}'));
    }
    while (_nodes.length > count) {
      _nodes.removeLast().dispose();
    }
    if (_current >= count) _current = count == 0 ? 0 : count - 1;
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i != _current;
    }
  }

  void _move(int to) {
    if (_nodes.isEmpty) return;
    final i = to.clamp(0, _nodes.length - 1);
    setState(() => _current = i);
    _nodes[i].requestFocus();
  }

  // Whether the keys are the rows', and not those of something in a detail.
  bool get _onRow =>
      widget.detailBuilder == null || _nodes.any((node) => node.hasFocus);

  // Whether a press on a row that has something inside opens it.
  bool get _pressOpens => !widget.selectable && widget.onActivate == null;

  void _press(R row, int index, {bool? extend, bool opens = false}) {
    setState(() => _current = index);
    if (opens) {
      widget.controller.toggleExpanded(row);
    } else if (widget.selectable) {
      widget.controller.toggle(
        row,
        extend: extend ?? HardwareKeyboard.instance.isShiftPressed,
      );
    } else {
      widget.onActivate?.call(row);
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!_onRow) return KeyEventResult.ignored;
    final key = event.logicalKey;
    // Control+Home is the first row, as in a spreadsheet.
    final ends =
        key == LogicalKeyboardKey.home || key == LogicalKeyboardKey.end;
    if (isShortcutHeld && !ends) return KeyEventResult.ignored;
    final rows = widget.controller.pageRows;
    if (key == LogicalKeyboardKey.arrowDown) {
      _move(_current + 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _move(_current - 1);
    } else if (key == LogicalKeyboardKey.home) {
      _move(0);
    } else if (key == LogicalKeyboardKey.end) {
      _move(_nodes.length - 1);
    } else if (key == LogicalKeyboardKey.space &&
        HardwareKeyboard.instance.isShiftPressed &&
        widget.selectable &&
        _current < rows.length) {
      _press(rows[_current], _current, extend: true);
    } else if ((key == LogicalKeyboardKey.arrowRight ||
            key == LogicalKeyboardKey.arrowLeft) &&
        _current < rows.length &&
        widget.detailBuilder?.call(context, rows[_current]) != null) {
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final open = (key == LogicalKeyboardKey.arrowRight) != rtl;
      final row = rows[_current];
      if (widget.controller.isExpanded(row) == open) {
        return KeyEventResult.ignored;
      }
      widget.controller.toggleExpanded(row);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _header(BuildContext context, RawDataColumn<R> column) {
    final c = widget.controller;
    final sort = c.sortOf(column.id);
    if (!column.sortable) {
      return Semantics(
        container: true,
        header: true,
        child: widget.headerBuilder(context, column, null, const {}),
      );
    }
    // A heading you can press, with its sort.
    return RawPressableHeading(
      child: RawButton(
        onPressed: () => c.sort(column.id),
        mouseCursor: widget.mouseCursor,
        semanticLabel: column.label,
        semanticValue: sort == null
            ? null
            : (widget.sortedHint ??
                  RawWidgetsLocalizations.of(context)
                      .dataTableSortedHint)(sort),
        excludeSemantics: true,
        builder: (context, states, _) =>
            widget.headerBuilder(context, column, sort, states),
      ),
    );
  }

  Widget _row(BuildContext context, R row, int i) {
    final c = widget.controller;
    final selected = c.isSelected(row);
    final activate = widget.onActivate;
    final detail = widget.detailBuilder?.call(context, row);
    final opens = detail != null && _pressOpens;
    void toggleExpanded() {
      setState(() => _current = i);
      c.toggleExpanded(row);
    }

    RawDataRowDetails<R> details([Set<WidgetState> states = const {}]) =>
        RawDataRowDetails(
          row: row,
          index: i,
          selected: selected,
          states: states,
          toggle: () => _press(row, i),
          isExpanded: detail != null && c.isExpanded(row),
          toggleExpanded: detail == null ? null : toggleExpanded,
        );
    final button = RawButton(
      key: ValueKey<Object>(c._key(row)),
      focusNode: _nodes[i],
      onPressed: () => _press(row, i, opens: opens),
      mouseCursor: widget.mouseCursor,
      selected: selected,
      semanticSelected: widget.selectable ? selected : null,
      checked: widget.selectable ? selected : null,
      role: widget.selectable
          ? RawButtonRole.checkbox
          : activate != null || opens
          ? RawButtonRole.button
          : RawButtonRole.none,
      shortcuts: activate != null && widget.selectable
          ? const {SingleActivator(LogicalKeyboardKey.enter): _OpenRowIntent()}
          : null,
      actions: activate != null && widget.selectable
          ? {
              _OpenRowIntent: CallbackAction<_OpenRowIntent>(
                onInvoke: (_) => activate(row),
              ),
            }
          : null,
      builder: (context, states, _) =>
          widget.rowBuilder(context, details(states), [
            for (final column in c.columns)
              widget.cellBuilder(context, row, column),
          ]),
    );
    if (detail == null) return button;
    final words = RawWidgetsLocalizations.of(context);
    return RawDisclosure(
      key: ValueKey<Object>(c._key(row)),
      expanded: c.isExpanded(row),
      // A press that opens it says so; else it has an action of its own.
      enabled: opens,
      motion: widget.motion,
      headerBuilder: (context, _) => opens
          ? button
          : Semantics(
              customSemanticsActions: {
                CustomSemanticsAction(
                  label: c.isExpanded(row)
                      ? words.expandedIconTapHint
                      : words.collapsedIconTapHint,
                ): toggleExpanded,
              },
              child: button,
            ),
      bodyBuilder: (context, region) {
        final inside =
            widget.detailRowBuilder?.call(
              context,
              details(),
              detail,
              region.animation,
            ) ??
            SizeTransition(
              sizeFactor: region.animation,
              alignment: Alignment.topCenter,
              child: SizedBox(width: double.infinity, child: detail),
            );
        return switch (widget.viewportWidth) {
          null => inside,
          final width => InView(width: width, child: inside),
        };
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final rows = c.pageRows;
    _syncNodes(rows.length);
    final header = [for (final column in c.columns) _header(context, column)];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.headerRowBuilder?.call(context, header) ??
            Row(children: [for (final h in header) Expanded(child: h)]),
        Shortcuts(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.keyA, control: true):
                _SelectPageIntent(),
            SingleActivator(LogicalKeyboardKey.keyA, meta: true):
                _SelectPageIntent(),
          },
          // The keys alone: no empty semantics node of its own between the
          // table and its rows.
          includeSemantics: false,
          child: Actions(
            actions: {
              _SelectPageIntent: _SelectPageAction(
                applies: () => _onRow,
                select: () => widget.selectable ? c.togglePage() : null,
              ),
            },
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              onKeyEvent: _key,
              child: FocusTraversalGroup(
                policy: ReadingOrderTraversalPolicy(
                  requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                      ?.requestFocusCallback,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < rows.length; i++)
                      _row(context, rows[i], i),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
