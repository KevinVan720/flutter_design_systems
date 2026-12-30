part of '../checks.dart';

/// Finds a dialog, a sheet or a popover that can't show a list as its content:
/// it throws, hides rows, or builds all rows of a long list at once.
///
/// It opens the overlay with a list of 30 rows in several layouts, such as a
/// [ListView] or a [Column] with a [Flexible] list, first without and then with
/// the on-screen keyboard. It stops at the first problem.
///
/// ```dart
/// final check = DesignListContentCheck(
///   limitsHeight: true,
///   open: (content) async {
///     await tester.pumpWidget(NotesApp(sheet: content));
///     await tester.tap(find.text('Open'));
///   },
/// );
/// expect(await check.check(tester), hasNoDesignProblems);
/// ```
@immutable
class DesignListContentCheck {
  /// Creates the check.
  const DesignListContentCheck({
    this.label = '',
    required this.open,
    required this.limitsHeight,
    this.group,
    this.keyboard = 336,
  }) : assert(keyboard == null || keyboard > 0);

  /// The name of what is checked, for the messages.
  final String label;

  /// Pumps the app and opens the overlay with `content`. The check waits until
  /// it is open.
  final Future<void> Function(Widget content) open;

  /// Whether the overlay limits the height of its content, so that a list in it
  /// scrolls by itself. With false, the overlay must scroll its content.
  final bool limitsHeight;

  /// Builds the design system's own list of rows, such as a card with lines
  /// between them; null if it has none.
  final Widget Function(List<Widget> rows)? group;

  /// The height of the on-screen keyboard, in logical pixels; null checks only
  /// without one.
  final double? keyboard;

  static const _rows = 30;
  static const _rowHeight = 48.0;

  // How far below its end each list builds rows ahead. Said here, as Flutter's
  // own changes: 250 pixels, and from 3.52 a share of the list's height, with
  // which a high list builds all thirty.
  static const _ahead = 250.0;

  static ListView _list(List<Widget> rows, {bool shrinkWrap = false}) =>
      ListView(
        shrinkWrap: shrinkWrap,
        scrollCacheExtent: const ScrollCacheExtent.pixels(_ahead),
        children: rows,
      );

  /// Opens the overlay with each list and checks it.
  Future<DesignReport> check(WidgetTester tester) async {
    final found = <String>[];
    final report = FlutterError.onError;
    for (final (name, builds, make) in _contents()) {
      final built = <int>{};
      final said = <String>[];
      FlutterError.onError = (details) =>
          said.add(_firstLineOf(details.exceptionAsString()));
      try {
        await tester.pumpWidget(const SizedBox());
        await open(
          _LimitedHeight(
            onMissing: () => said.add('its height has no limit'),
            needed: limitsHeight,
            child: make(_rowsOf(built)),
          ),
        );
        await _settle(tester, 20);
        if (said.isEmpty) said.addAll(_read(tester, built, builds));
        if (keyboard case final height? when said.isEmpty) {
          final view = tester.view;
          final insets = _copyOf(view.viewInsets);
          final padding = _copyOf(view.padding);
          await _raiseKeyboard(tester, view, height);
          final end = await _readAbove(tester, height);
          if (said.isEmpty) said.addAll(end);
          view
            ..viewInsets = insets
            ..padding = padding;
          await _settle(tester, 12);
        }
      } catch (error) {
        said.add(_firstLineOf('$error'));
      } finally {
        FlutterError.onError = report;
      }
      if (said.isEmpty) continue;
      found.add('$name: ${said.first}');
      // What threw may have left the tree broken for the next.
      break;
    }
    return DesignReport(label, found);
  }

  // Each content's name, whether it builds only the rows it shows, and how it
  // is made of its rows.
  List<(String, bool, Widget Function(List<Widget> rows))> _contents() => [
    if (limitsHeight) ...[
      ('a ListView', true, _list),
      (
        'a ListView in a fixed width',
        true,
        (rows) => SizedBox(width: 240, child: _list(rows)),
      ),
      (
        'a Column with an Expanded ListView',
        true,
        (rows) => Column(
          children: [
            const Text('Head'),
            Expanded(child: _list(rows)),
          ],
        ),
      ),
    ],
    if (group case final group?) ('its own group of rows', false, group),
    (
      'a Column with a Flexible ListView',
      limitsHeight,
      (rows) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Head'),
          Flexible(child: _list(rows, shrinkWrap: true)),
        ],
      ),
    ),
    (
      'a ListView that shrinks to its rows',
      limitsHeight,
      (rows) => _list(rows, shrinkWrap: true),
    ),
  ];

  static List<Widget> _rowsOf(Set<int> built) => [
    for (var i = 1; i <= _rows; i++)
      Builder(
        builder: (context) {
          built.add(i);
          return SizedBox(
            height: _rowHeight,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('Row $i'),
            ),
          );
        },
      ),
  ];

  static List<String> _read(WidgetTester tester, Set<int> built, bool builds) {
    final screen =
        Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
    final first = _rowIn(tester, 1, screen);
    if (first == null) return const ["its first row doesn't show"];
    if (!builds) return const [];
    final shows = (screen.height / _rowHeight).ceil();
    // The rows a screen holds, and those a list keeps ready below them.
    final ready = (_ahead / _rowHeight).ceil();
    return [
      if (built.length > shows + ready)
        'builds ${built.length} rows where a screen holds $shows',
    ];
  }

  static Future<List<String>> _readAbove(
    WidgetTester tester,
    double height,
  ) async {
    final screen =
        Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
    final free = Rect.fromLTRB(0, 0, screen.width, screen.height - height);
    final first = find.text('Row 1').evaluate().firstOrNull;
    if (first == null) return const ["its first row goes with the keyboard"];
    final lists = <ScrollableState>[];
    for (
      var up = first.findAncestorStateOfType<ScrollableState>();
      up != null;
      up = up.context.findAncestorStateOfType<ScrollableState>()
    ) {
      if (up.position.axis == Axis.vertical) lists.add(up);
    }
    // To its end twice: a list that builds its rows as it goes learns its
    // length on the way.
    for (var i = 0; i < 2; i++) {
      for (final list in lists) {
        if (!list.mounted || !list.position.hasContentDimensions) continue;
        list.position.jumpTo(list.position.maxScrollExtent);
        await _settle(tester, 2);
      }
    }
    return [
      if (_rowIn(tester, _rows, free) == null)
        "its last row can't be scrolled to over the keyboard",
    ];
  }

  // Where row [i] stands, whole in [free]; null where it doesn't.
  static Rect? _rowIn(WidgetTester tester, int i, Rect free) {
    final row = find.text('Row $i').evaluate().firstOrNull?.renderObject;
    if (row is! RenderBox || !row.hasSize) return null;
    final shown = _uncut(row, Offset.zero & row.size).intersect(free);
    return shown.height >= row.size.height - 1 && shown.width > 0
        ? shown
        : null;
  }

  static String _firstLineOf(String error) => error.trim().split('\n').first;
}

// Tells of a height without a limit, in which a list or an Expanded throws,
// and gives [child] one.
class _LimitedHeight extends SingleChildRenderObjectWidget {
  const _LimitedHeight({
    required this.onMissing,
    required this.needed,
    required super.child,
  });

  final VoidCallback onMissing;
  final bool needed;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLimitedHeight(onMissing, needed: needed);
}

class _RenderLimitedHeight extends RenderProxyBox {
  _RenderLimitedHeight(this.onMissing, {required this.needed});

  final VoidCallback onMissing;
  final bool needed;

  @override
  void performLayout() {
    if (!needed || constraints.hasBoundedHeight) return super.performLayout();
    onMissing();
    final child = this.child!
      ..layout(constraints.copyWith(maxHeight: 100), parentUsesSize: true);
    size = child.size;
  }
}
