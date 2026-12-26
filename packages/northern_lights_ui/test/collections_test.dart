import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:northern_lights_ui/src/parts/scroll_area.dart';

import 'support.dart';

typedef _Item = ({String name, int count});

const List<_Item> _items = [
  (name: 'Oak frame', count: 4),
  (name: 'Canvas', count: 12),
  (name: 'Lamp', count: 7),
];

const Map<String, List<String>> _folders = {
  'Work': ['Invoices', 'Contracts'],
  'Home': [],
};

/// Keeps what a part's controller needs for as long as it shows.
class _Table extends StatefulWidget {
  const _Table({this.onActivate, this.onController});

  final ValueChanged<_Item>? onActivate;
  final ValueChanged<AuroraDataTableController<_Item>>? onController;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  final stock = AuroraDataTableController<_Item>(
    rows: _items,
    rowKey: (item) => item.name,
    columns: [
      AuroraDataColumn(id: 'name', label: 'Name', sortKey: (item) => item.name),
      AuroraDataColumn(
        id: 'count',
        label: 'In stock',
        numeric: true,
        sortKey: (item) => item.count,
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    widget.onController?.call(stock);
  }

  @override
  void dispose() {
    stock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuroraDataTable<_Item>(
    controller: stock,
    onActivate: widget.onActivate,
    cellBuilder: (context, item, column) =>
        Text(column.id == 'name' ? item.name : '${item.count}'),
  );
}

class _Tree extends StatefulWidget {
  const _Tree({this.onActivate, this.onController});

  final ValueChanged<String>? onActivate;
  final ValueChanged<AuroraTreeController<String>>? onController;

  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  final folders = AuroraTreeController<String>(
    roots: _folders.keys.toList(),
    childrenOf: (name) => _folders[name] ?? const [],
  );

  @override
  void initState() {
    super.initState();
    widget.onController?.call(folders);
  }

  @override
  void dispose() {
    folders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuroraTree<String>(
    controller: folders,
    labelOf: (name) => name,
    iconOf: (name, {required expanded}) => const AuroraIcon(AuroraIcons.folder),
    onActivate: widget.onActivate,
    semanticLabel: 'Folders',
  );
}

class _Stops extends StatefulWidget {
  const _Stops({this.onReorder});

  final ValueChanged<List<String>>? onReorder;

  @override
  State<_Stops> createState() => _StopsState();
}

class _StopsState extends State<_Stops> {
  final stops = ['Lisbon', 'Porto', 'Braga'];

  @override
  Widget build(BuildContext context) => AuroraReorderableList<String>(
    items: stops,
    labelOf: (stop) => stop,
    onReorder: (from, to) {
      setState(() => stops.insert(to, stops.removeAt(from)));
      widget.onReorder?.call(stops);
    },
  );
}

class _Scroll extends StatefulWidget {
  const _Scroll({this.onController});

  final ValueChanged<ScrollController>? onController;

  @override
  State<_Scroll> createState() => _ScrollState();
}

class _ScrollState extends State<_Scroll> {
  final scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.onController?.call(scroll);
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 160,
    child: AuroraScrollArea(
      controller: scroll,
      alwaysShown: true,
      semanticLabel: 'Stops',
      child: ListView.builder(
        controller: scroll,
        itemCount: 30,
        itemExtent: 40,
        itemBuilder: (context, i) => Text('Stop $i'),
      ),
    ),
  );
}

Widget _swipe({VoidCallback? onDelete, VoidCallback? onKeep}) =>
    AuroraSwipeActions(
      startActions: [
        AuroraSwipeAction(label: 'Keep', onPressed: onKeep ?? () {}),
      ],
      endActions: [
        AuroraSwipeAction(
          label: 'Delete',
          leading: const AuroraIcon(AuroraIcons.trash),
          isDestructiveAction: true,
          onPressed: onDelete ?? () {},
        ),
      ],
      child: const AuroraListTile(title: Text('Budget review')),
    );

Widget _split({ValueChanged<double>? onChanged}) => SizedBox(
  height: 120,
  child: AuroraSplitView(
    semanticLabel: 'Width of the list',
    minFirst: 60,
    minSecond: 60,
    onChanged: onChanged,
    first: const Text('List', key: Key('first')),
    second: const Text('File', key: Key('second')),
  ),
);

Widget _carousel({ValueChanged<int>? onPageChanged}) => AuroraCarousel(
  itemCount: 3,
  height: 120,
  semanticLabel: 'Rooms',
  onPageChanged: onPageChanged,
  itemBuilder: (context, index) => ColoredBox(
    color: const Color(0xFF444444),
    child: Center(child: Text('Room $index')),
  ),
);

final _sent = DateTime(2026, 5, 4, 15, 41);

Widget _bubble({
  AuroraChatStatus status = AuroraChatStatus.read,
  AuroraChatSide side = AuroraChatSide.outgoing,
  VoidCallback? onRetry,
}) => AuroraChatBubble(
  side: side,
  text: 'I will bring the prints on Tuesday, if the frames are dry.',
  sender: side == AuroraChatSide.incoming ? 'Maya Reed' : null,
  time: _sent,
  status: side == AuroraChatSide.outgoing ? status : null,
  onRetry: onRetry,
);

double _light(WidgetTester tester, Finder of) {
  var most = 0.0;
  for (final surface in tester.widgetList<AuroraSurface>(
    find.descendant(of: of, matching: find.byType(AuroraSurface)),
  )) {
    final strength = surface.face.flare?.strength ?? 0;
    if (strength > most) most = strength;
  }
  return most;
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _click(WidgetTester tester, TestGesture mouse, Finder on) async {
  await mouse.down(tester.getCenter(on));
  await tester.pump(const Duration(milliseconds: 30));
  await mouse.up();
  await tester.pumpAndSettle();
}

Future<void> _keys(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
  for (final key in keys) {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }
}

void main() {
  loadTheLight();

  final parts = <String, Widget Function()>{
    'data table': () => const _Table(),
    'tree': () => const _Tree(),
    'reorderable list': () => const _Stops(),
    'swipe actions': _swipe,
    'refresh indicator': () => SizedBox(
      height: 160,
      child: AuroraRefreshIndicator(
        onRefresh: () async {},
        child: ListView(children: const [Text('One'), Text('Two')]),
      ),
    ),
    'scroll area': () => const _Scroll(),
    'split view': _split,
    'split view, one over the other': () => const SizedBox(
      height: 200,
      child: AuroraSplitView(
        axis: Axis.vertical,
        first: Text('List'),
        second: Text('File'),
      ),
    ),
    'chat bubble': _bubble,
    'chat bubble from another': () => _bubble(side: AuroraChatSide.incoming),
  };
  buildsEverywhere({
    ...parts,
    'carousel': _carousel,
    'carousel that shows its neighbours': () => AuroraCarousel(
      itemCount: 3,
      height: 120,
      viewportFraction: 0.7,
      itemBuilder: (context, index) => Text('Room $index'),
    ),
    'chat bubble that was not sent': () =>
        _bubble(status: AuroraChatStatus.failed, onRetry: () {}),
  });

  for (final MapEntry(key: name, value: build) in parts.entries) {
    testWidgets('$name is grey at rest', (tester) async {
      await show(tester, build());
      expect((await colour(tester)).most, lessThan(12));
    });
  }

  group('data table', () {
    testWidgets('sorts by a heading under a mouse', (tester) async {
      await show(tester, const _Table());
      final mouse = await _mouse(tester);
      await _click(tester, mouse, find.text('Name'));
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(top('Canvas'), lessThan(top('Lamp')));
      expect(top('Lamp'), lessThan(top('Oak frame')));
      await _click(tester, mouse, find.text('Name'));
      expect(top('Oak frame'), lessThan(top('Lamp')));
    });

    testWidgets('chooses a row under a finger, and all by the box above', (
      tester,
    ) async {
      late AuroraDataTableController<_Item> stock;
      await show(tester, _Table(onController: (value) => stock = value));
      await tester.tap(find.text('Canvas'));
      await tester.pumpAndSettle();
      expect(stock.isSelected(_items[1]), isTrue);
      expect((await colour(tester)).most, greaterThan(50));
      await tester.tap(find.byType(AuroraCheckbox).first);
      await tester.pumpAndSettle();
      expect(_items.every(stock.isSelected), isTrue);
    });

    testWidgets('is used by the keyboard', (tester) async {
      late AuroraDataTableController<_Item> stock;
      _Item? opened;
      await show(
        tester,
        _Table(
          onController: (value) => stock = value,
          onActivate: (item) => opened = item,
        ),
      );
      // The box, two headings, then the rows.
      await _keys(tester, const [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.space,
      ]);
      expect(stock.isSelected(_items[1]), isTrue);
      await _keys(tester, const [LogicalKeyboardKey.enter]);
      expect(opened, _items[1]);
    });

    testWidgets('puts figures at the end from right to left too', (
      tester,
    ) async {
      await show(tester, const _Table(), direction: TextDirection.rtl);
      expect(
        tester.getCenter(find.text('12')).dx,
        lessThan(tester.getCenter(find.text('Canvas')).dx),
      );
    });

    testWidgets('goes sideways where it has no room', (tester) async {
      await show(tester, const _Table(), width: 160, scale: 2);
      expect(tester.takeException(), isNull);
      final before = tester.getTopLeft(find.text('In stock')).dx;
      await tester.drag(find.text('Lamp'), const Offset(-100, 0));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('In stock')).dx, lessThan(before));
    });
  });

  group('tree', () {
    testWidgets('its arrow grows with the words', (tester) async {
      final arrow = find.descendant(
        of: find.byType(AnimatedRotation).first,
        matching: find.byType(AuroraIcon),
      );
      await show(tester, const _Tree());
      final side = tester.getSize(arrow).width;
      await show(
        tester,
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _Tree(),
        ),
      );
      expect(tester.getSize(arrow).width, side * 2);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('opens by its arrow and lights the row chosen', (tester) async {
      late AuroraTreeController<String> folders;
      String? opened;
      await show(
        tester,
        _Tree(
          onController: (value) => folders = value,
          onActivate: (name) => opened = name,
        ),
      );
      expect(find.text('Invoices'), findsNothing);
      final mouse = await _mouse(tester);
      await _click(tester, mouse, find.byType(AnimatedRotation).first);
      expect(find.text('Invoices'), findsOneWidget);
      expect(_light(tester, find.byType(_Tree)), 0);
      await tester.tap(find.text('Invoices'));
      await tester.pumpAndSettle();
      expect(opened, 'Invoices');
      expect(folders.isSelected('Invoices'), isTrue);
      expect(_light(tester, find.byType(_Tree)), greaterThan(0));
    });

    testWidgets('is used by the keyboard, either way round', (tester) async {
      for (final (direction, open) in const [
        (TextDirection.ltr, LogicalKeyboardKey.arrowRight),
        (TextDirection.rtl, LogicalKeyboardKey.arrowLeft),
      ]) {
        await tester.pumpWidget(const SizedBox());
        String? opened;
        await show(
          tester,
          _Tree(onActivate: (name) => opened = name),
          direction: direction,
        );
        await _keys(tester, [LogicalKeyboardKey.tab, open]);
        expect(find.text('Invoices'), findsOneWidget, reason: '$direction');
        await _keys(tester, const [
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.enter,
        ]);
        expect(opened, 'Invoices');
      }
    });
  });

  group('reorderable list', () {
    testWidgets('moves a row by its handle, and lights it meanwhile', (
      tester,
    ) async {
      List<String>? order;
      await show(tester, _Stops(onReorder: (stops) => order = stops));
      final handle = find.byWidgetPredicate(
        (widget) =>
            widget is AuroraIcon && widget.icon == AuroraIcons.dragHandle,
      );
      final mouse = await _mouse(tester);
      await mouse.down(tester.getCenter(handle.first));
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 0; i < 8; i++) {
        await mouse.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(_light(tester, find.byType(Overlay).first), greaterThan(0));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(order, ['Porto', 'Lisbon', 'Braga']);
      expect(_light(tester, find.byType(Overlay).first), 0);
    });

    testWidgets('moves a row by the keyboard', (tester) async {
      List<String>? order;
      await show(tester, _Stops(onReorder: (stops) => order = stops));
      await _keys(tester, const [LogicalKeyboardKey.tab]);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(order, ['Porto', 'Lisbon', 'Braga']);
    });

    testWidgets('moves a row by a long press', (tester) async {
      List<String>? order;
      await show(tester, _Stops(onReorder: (stops) => order = stops));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Lisbon')),
      );
      await tester.pump(const Duration(milliseconds: 700));
      for (var i = 0; i < 8; i++) {
        await finger.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(order, ['Porto', 'Lisbon', 'Braga']);
    });
  });

  group('swipe actions', () {
    testWidgets('come with a swipe towards either side', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(const SizedBox());
        var deleted = 0;
        await show(
          tester,
          _swipe(onDelete: () => deleted++),
          direction: direction,
        );
        final way = direction == TextDirection.ltr ? -1.0 : 1.0;
        await tester.drag(find.text('Budget review'), Offset(90 * way, 0));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(deleted, 1, reason: '$direction');
      }
    });

    testWidgets('light the one a long swipe runs', (tester) async {
      var deleted = 0;
      await show(tester, _swipe(onDelete: () => deleted++));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Budget review')),
      );
      for (var i = 0; i < 16; i++) {
        await finger.moveBy(const Offset(-20, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(_light(tester, find.byType(AuroraSwipeActions)), greaterThan(0));
      await finger.up();
      await tester.pumpAndSettle();
      expect(deleted, 1);
    });
  });

  testWidgets('a pull refreshes a list, and the light runs meanwhile', (
    tester,
  ) async {
    final done = Completer<void>();
    var refreshed = 0;
    await show(
      tester,
      SizedBox(
        height: 300,
        child: AuroraRefreshIndicator(
          onRefresh: () {
            refreshed++;
            return done.future;
          },
          child: ListView(children: const [Text('One'), Text('Two')]),
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.text('One')),
    );
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(0, 15));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(_light(tester, find.byType(AuroraRefreshIndicator)), greaterThan(0));
    await finger.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(refreshed, 1);
    expect(
      tester
          .widgetList<AuroraSurface>(find.byType(AuroraSurface))
          .any((surface) => surface.busy),
      isTrue,
    );
    done.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AuroraSurface), findsNothing);
  });

  group('scroll area', () {
    testWidgets('scrolls by its bar', (tester) async {
      late ScrollController scroll;
      await show(tester, _Scroll(onController: (value) => scroll = value));
      final box = tester.getRect(find.byType(AuroraScrollArea));
      final mouse = await _mouse(tester);
      await mouse.down(box.topRight + const Offset(-5, 10));
      await tester.pump();
      for (var i = 0; i < 8; i++) {
        await mouse.moveBy(const Offset(0, 5));
        await tester.pump();
      }
      await mouse.up();
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(100));
    });

    testWidgets('scrolls by the keyboard and shows where that is', (
      tester,
    ) async {
      late ScrollController scroll;
      await show(tester, _Scroll(onController: (value) => scroll = value));
      BoxBorder? line() =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: find.byType(AuroraFocusFrame),
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .border;
      expect(line(), isNull);
      await _keys(tester, const [LogicalKeyboardKey.tab]);
      expect(line(), isNotNull);
      await _keys(tester, const [LogicalKeyboardKey.arrowDown]);
      expect(scroll.offset, greaterThan(0));
      await _keys(tester, const [LogicalKeyboardKey.end]);
      expect(scroll.offset, scroll.position.maxScrollExtent);
    });
  });

  group('split view', () {
    testWidgets('is dragged, and lit while it is held', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(const SizedBox());
        double? share;
        await show(
          tester,
          _split(onChanged: (value) => share = value),
          direction: direction,
        );
        final mouse = await tester.startGesture(
          tester.getCenter(find.byType(AuroraSplitView)),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();
        await mouse.moveBy(const Offset(40, 0));
        await tester.pump(const Duration(milliseconds: 200));
        expect(_light(tester, find.byType(AuroraSplitView)), greaterThan(0));
        await mouse.up();
        await tester.pumpAndSettle();
        expect(_light(tester, find.byType(AuroraSplitView)), 0);
        expect(
          share,
          direction == TextDirection.ltr ? greaterThan(0.55) : lessThan(0.45),
        );
      }
    });

    testWidgets('moves with the arrow keys', (tester) async {
      double? share;
      await show(tester, _split(onChanged: (value) => share = value));
      await _keys(tester, const [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.arrowRight,
      ]);
      expect(share, greaterThan(0.5));
    });
  });

  group('carousel', () {
    testWidgets('turns by a swipe, a button, a dot and the keys', (
      tester,
    ) async {
      final pages = <int>[];
      await show(tester, _carousel(onPageChanged: pages.add));
      expect((await colour(tester)).most, greaterThan(40));
      await tester.fling(find.text('Room 0'), const Offset(-200, 0), 900);
      await tester.pumpAndSettle();
      expect(pages.last, 1);
      await tester.tap(find.byType(AuroraIconButton).last);
      await tester.pumpAndSettle();
      expect(pages.last, 2);
      await tester.tap(find.byType(AuroraIconButton).first);
      await tester.pumpAndSettle();
      expect(pages.last, 1);
      await _keys(tester, const [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.arrowRight,
      ]);
      expect(pages.last, 2);
    });
  });

  group('chat bubble', () {
    testWidgets('stands on its own side', (tester) async {
      for (final direction in TextDirection.values) {
        final ltr = direction == TextDirection.ltr;
        await show(tester, _bubble(), direction: direction);
        final page = tester.getRect(find.byType(AuroraChatBubble));
        final mine = tester.getRect(find.byType(AuroraSurface));
        expect(ltr ? mine.right : mine.left, ltr ? page.right : page.left);
        expect(mine.width, lessThanOrEqualTo(page.width * 0.8 + 0.5));
        await show(
          tester,
          _bubble(side: AuroraChatSide.incoming),
          direction: direction,
        );
        final theirs = tester.getRect(find.byType(AuroraSurface));
        expect(ltr ? theirs.left : theirs.right, ltr ? page.left : page.right);
        expect(find.text('Maya Reed'), findsOneWidget);
      }
    });

    testWidgets('has the light run round it while it is on its way', (
      tester,
    ) async {
      await show(
        tester,
        _bubble(status: AuroraChatStatus.sending),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.widget<AuroraSurface>(find.byType(AuroraSurface)).busy,
        isTrue,
      );
      await show(tester, _bubble());
      expect(
        tester.widget<AuroraSurface>(find.byType(AuroraSurface)).busy,
        isFalse,
      );
    });

    testWidgets('is sent again by its button', (tester) async {
      var again = 0;
      await show(
        tester,
        _bubble(status: AuroraChatStatus.failed, onRetry: () => again++),
      );
      expect((await colour(tester)).most, greaterThan(60));
      await tester.tap(find.byType(AuroraLink));
      expect(again, 1);
      await _keys(tester, const [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.enter,
      ]);
      expect(again, 2);
    });
  });
}
