/// A list, with the details of the selected item beside it or on a new page.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'adaptive_shell.dart';
import 'internal/panes.dart';
import 'split_view.dart';

/// A list and the details of its selected item: side by side when there is
/// space, otherwise with the details on a new page.
///
/// It changes between the two when its width changes. An item stays selected
/// while it does.
///
/// ```dart
/// RawListDetail<String>(
///   selectedItem: null,
///   onSelectedItemChanged: (item) {},
///   listBuilder: (context) => const Text('Inbox'),
///   detailBuilder: (context, item) => Text(item),
///   detailRouteBuilder: (builder) => PageRouteBuilder<void>(
///     pageBuilder: (context, _, _) => builder(context),
///   ),
/// )
/// ```
///
/// {@category Navigation & shell}
class RawListDetail<T extends Object> extends StatefulWidget {
  /// A list with the details of [selectedItem].
  const RawListDetail({
    super.key,
    required this.selectedItem,
    required this.onSelectedItemChanged,
    required this.listBuilder,
    required this.detailBuilder,
    required this.detailRouteBuilder,
    this.emptyDetailBuilder,
    this.sideBySide,
    this.dividerBuilder,
    this.listWidth = 360,
  }) : assert(listWidth > 0);

  /// The selected item; null for none.
  final T? selectedItem;

  /// Called with null when the user goes back from the page with the details.
  /// Call it yourself with the item that is pressed in the list.
  final ValueChanged<T?> onSelectedItemChanged;

  /// Builds the list.
  final WidgetBuilder listBuilder;

  /// Builds the details of an item.
  final Widget Function(BuildContext context, T item) detailBuilder;

  /// Returns the route for the details when there is little space, such as your
  /// design system's page route. Pass it `builder`.
  final Route<void> Function(WidgetBuilder builder) detailRouteBuilder;

  /// Builds what stands beside the list when no item is selected; null shows
  /// nothing.
  final WidgetBuilder? emptyDetailBuilder;

  /// Whether the two are side by side; null does so from a width of 840.
  final bool? sideBySide;

  /// Builds a divider with which the user can resize the list; null keeps the
  /// list at [listWidth].
  final RawDividerBuilder? dividerBuilder;

  /// The width of the list when they are side by side. With a [dividerBuilder]
  /// it is only the width at the start.
  final double listWidth;

  @override
  State<RawListDetail<T>> createState() => _RawListDetailState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('selectedItem', selectedItem))
      ..add(
        ObjectFlagProperty<ValueChanged<T?>>.has(
          'onSelectedItemChanged',
          onSelectedItemChanged,
        ),
      )
      ..add(ObjectFlagProperty<WidgetBuilder>.has('listBuilder', listBuilder))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext, T)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<Route<void> Function(WidgetBuilder)>.has(
          'detailRouteBuilder',
          detailRouteBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has(
          'emptyDetailBuilder',
          emptyDetailBuilder,
        ),
      )
      ..add(
        FlagProperty(
          'sideBySide',
          value: sideBySide,
          ifTrue: 'side by side',
          ifFalse: 'list alone',
        ),
      )
      ..add(
        ObjectFlagProperty<RawDividerBuilder>.has(
          'dividerBuilder',
          dividerBuilder,
        ),
      )
      ..add(DoubleProperty('listWidth', listWidth, defaultValue: 360));
  }
}

class _RawListDetailState<T extends Object> extends State<RawListDetail<T>> {
  // The list keeps its state (its scroll) as the layout changes.
  final GlobalKey _list = GlobalKey(debugLabel: 'RawListDetail list');
  Route<void>? _pushed;
  T? _pushedItem;
  bool _wide = false;
  bool _syncing = false;
  // Its width and the window's when it was last laid out.
  double? _laidOut;
  double? _windowThen;

  @override
  void dispose() {
    _drop();
    super.dispose();
  }

  // After the frame: a narrow list-detail pushes its chosen item's detail,
  // or drops a pushed detail no longer wanted.
  void _scheduleSync() {
    if (_syncing) return;
    _syncing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncing = false;
      if (mounted) _sync();
    });
  }

  void _sync() {
    final item = widget.selectedItem;
    if (_wide) return _drop();
    if (item == null) return _close();
    if (_pushed != null && _pushedItem == item) return;
    _drop();
    final route = widget.detailRouteBuilder(
      (context) => widget.detailBuilder(context, item),
    );
    _pushed = route;
    _pushedItem = item;
    Navigator.of(context).push(route).whenComplete(() {
      if (!identical(_pushed, route)) return;
      _pushed = null;
      _pushedItem = null;
      if (mounted) widget.onSelectedItemChanged(null);
    });
  }

  // The app cleared the choice: the pushed detail leaves as its route does on
  // a way back, and says nothing of it. Under another route, or with a step
  // back of its own, it has no movement to show.
  void _close() {
    final route = _pushed;
    if (route == null || !route.isCurrent || route.willHandlePopInternally) {
      return _drop();
    }
    _pushed = null;
    _pushedItem = null;
    route.navigator?.pop();
  }

  // Takes a pushed detail away without clearing the choice.
  void _drop() {
    final route = _pushed;
    _pushed = null;
    _pushedItem = null;
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
  }

  bool _wideAt(double width) =>
      widget.sideBySide ??
      RawWindowSizeClass.fromWidth(width).index >=
          RawWindowSizeClass.expanded.index;

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.sizeOf(context).width;
    final laidOut = _laidOut;
    final then = _windowThen;
    // Covered by its pushed detail, it is not laid out: its width follows
    // the window's change, and a window grown wide takes the detail back.
    if (_pushed != null && laidOut != null && then != null && window != then) {
      _wide = _wideAt(laidOut + window - then);
      _scheduleSync();
    }
    return LayoutBuilder(builder: _layout);
  }

  Widget _layout(BuildContext context, BoxConstraints constraints) {
    final window = MediaQuery.sizeOf(context).width;
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : window;
    // Covered, it builds on its last constraints: the window's guess holds.
    final stale = _pushed != null && width == _laidOut && window != _windowThen;
    if (!stale) {
      _laidOut = width;
      _windowThen = window;
      _wide = _wideAt(width);
    }
    _scheduleSync();
    final list = KeyedSubtree(
      key: _list,
      child: Pane(
        debugLabel: 'RawListDetail list',
        child: Builder(builder: widget.listBuilder),
      ),
    );
    if (!_wide) return PaneCycle(child: list);
    final item = widget.selectedItem;
    final Widget detail = Pane(
      debugLabel: 'RawListDetail detail',
      child: item == null
          ? (widget.emptyDetailBuilder?.call(context) ??
                const SizedBox.expand())
          : KeyedSubtree(
              key: ValueKey<T>(item),
              child: Builder(
                builder: (context) => widget.detailBuilder(context, item),
              ),
            ),
    );
    final divider = widget.dividerBuilder;
    final Widget panes = divider == null
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: widget.listWidth.clamp(0, width).toDouble(),
                child: list,
              ),
              Expanded(child: detail),
            ],
          )
        : RawSplitView(
            first: list,
            second: detail,
            dividerBuilder: divider,
            initialFraction: (widget.listWidth / width).clamp(0.0, 1.0),
          );
    return PaneCycle(child: panes);
  }
}
