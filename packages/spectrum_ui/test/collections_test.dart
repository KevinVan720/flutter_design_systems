import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui/src/icons/icons.dart';
import 'package:spectrum_ui/src/icons/marks.dart';
import 'package:spectrum_ui/src/parts/scroll_area.dart';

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
  final ValueChanged<SpectrumDataTableController<_Item>>? onController;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  final stock = SpectrumDataTableController<_Item>(
    rows: _items,
    rowKey: (item) => item.name,
    columns: [
      SpectrumDataColumn(
        id: 'name',
        label: 'Name',
        sortKey: (item) => item.name,
      ),
      SpectrumDataColumn(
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
  Widget build(BuildContext context) => SpectrumDataTable<_Item>(
    controller: stock,
    onActivate: widget.onActivate,
    cellBuilder: (context, item, column) =>
        Text(column.id == 'name' ? item.name : '${item.count}'),
  );
}

class _Tree extends StatefulWidget {
  const _Tree({this.onActivate, this.onController});

  final ValueChanged<String>? onActivate;
  final ValueChanged<SpectrumTreeController<String>>? onController;

  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  final folders = SpectrumTreeController<String>(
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
  Widget build(BuildContext context) => SpectrumTree<String>(
    controller: folders,
    labelOf: (name) => name,
    iconOf: (name, {required expanded}) =>
        const SpectrumIcon(SpectrumIcons.folder),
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
  Widget build(BuildContext context) => SpectrumReorderableList<String>(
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
    child: SpectrumScrollArea(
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
    SpectrumSwipeActions(
      startActions: [
        SpectrumSwipeAction(label: 'Keep', onPressed: onKeep ?? () {}),
      ],
      endActions: [
        SpectrumSwipeAction(
          label: 'Delete',
          leading: const SpectrumIcon(SpectrumIcons.delete),
          isDestructiveAction: true,
          onPressed: onDelete ?? () {},
        ),
      ],
      child: const SpectrumListTile(title: Text('Budget review')),
    );

Widget _split({ValueChanged<double>? onChanged}) => SizedBox(
  height: 120,
  child: SpectrumSplitView(
    semanticLabel: 'Width of the list',
    minFirst: 60,
    minSecond: 60,
    onChanged: onChanged,
    first: const Text('List', key: Key('first')),
    second: const Text('File', key: Key('second')),
  ),
);

Widget _carousel({ValueChanged<int>? onPageChanged}) => SpectrumCarousel(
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
  SpectrumChatStatus status = SpectrumChatStatus.read,
  SpectrumChatSide side = SpectrumChatSide.outgoing,
  VoidCallback? onRetry,
}) => SpectrumChatBubble(
  side: side,
  text: 'I will bring the prints on Tuesday, if the frames are dry.',
  sender: side == SpectrumChatSide.incoming ? 'Maya Reed' : null,
  time: _sent,
  status: side == SpectrumChatSide.outgoing ? status : null,
  onRetry: onRetry,
);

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
  final parts = <String, Widget Function()>{
    'data table': () => const _Table(),
    'tree': () => const _Tree(),
    'reorderable list': () => const _Stops(),
    'swipe actions': _swipe,
    'refresh indicator': () => SizedBox(
      height: 160,
      child: SpectrumRefreshIndicator(
        onRefresh: () async {},
        child: ListView(children: const [Text('One'), Text('Two')]),
      ),
    ),
    'scroll area': () => const _Scroll(),
    'split view': _split,
    'split view, one over the other': () => const SizedBox(
      height: 200,
      child: SpectrumSplitView(
        axis: Axis.vertical,
        first: Text('List'),
        second: Text('File'),
      ),
    ),
    'chat bubble': _bubble,
    'chat bubble from another': () => _bubble(side: SpectrumChatSide.incoming),
  };
  buildsEverywhere({
    ...parts,
    'carousel': _carousel,
    'carousel that shows its neighbours': () => SpectrumCarousel(
      itemCount: 3,
      height: 120,
      viewportFraction: 0.7,
      itemBuilder: (context, index) => Text('Room $index'),
    ),
    'chat bubble that was not sent': () =>
        _bubble(status: SpectrumChatStatus.failed, onRetry: () {}),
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
      late SpectrumDataTableController<_Item> stock;
      await show(tester, _Table(onController: (value) => stock = value));
      await tester.tap(find.text('Canvas'));
      await tester.pumpAndSettle();
      expect(stock.isSelected(_items[1]), isTrue);
      await tester.tap(find.byType(SpectrumCheckbox).first);
      await tester.pumpAndSettle();
      expect(_items.every(stock.isSelected), isTrue);
    });

    testWidgets('is used by the keyboard', (tester) async {
      late SpectrumDataTableController<_Item> stock;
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
      final arrow = find.byType(SpectrumMark).first;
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

    testWidgets('opens by its arrow and chooses a row', (tester) async {
      late SpectrumTreeController<String> folders;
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
      await _click(tester, mouse, find.byType(SpectrumMark).first);
      expect(find.text('Invoices'), findsOneWidget);
      await tester.tap(find.text('Invoices'));
      await tester.pumpAndSettle();
      expect(opened, 'Invoices');
      expect(folders.isSelected('Invoices'), isTrue);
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
    for (final (name, platform) in [
      ('finger', TargetPlatform.iOS),
      ('mouse', TargetPlatform.macOS),
    ]) {
      for (final direction in TextDirection.values) {
        testWidgets('its grips stand on the edge of its room, '
            '$name, ${direction.name}', (tester) async {
          await show(
            tester,
            SpectrumReorderableList<String>(
              style: const SpectrumStyle(
                padding: WidgetStatePropertyAll(EdgeInsets.zero),
              ),
              items: const ['One', 'Two'],
              labelOf: (item) => item,
              onReorder: (_, _) {},
            ),
            direction: direction,
          );
          final list = tester.getRect(
            find.byType(SpectrumReorderableList<String>),
          );
          final grip = tester.getRect(find.byType(SpectrumMark).first);
          if (direction == TextDirection.ltr) {
            expect(grip.left, moreOrLessEquals(list.left));
          } else {
            expect(grip.right, moreOrLessEquals(list.right));
          }
        }, variant: TargetPlatformVariant.only(platform));
      }
    }

    testWidgets('moves a row by its handle', (tester) async {
      List<String>? order;
      await show(tester, _Stops(onReorder: (stops) => order = stops));
      final handle = find.byWidgetPredicate(
        (widget) =>
            widget is SpectrumMark && widget.mark == SpectrumMarks.dragHandle,
      );
      final mouse = await _mouse(tester);
      await mouse.down(tester.getCenter(handle.first));
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 0; i < 6; i++) {
        await mouse.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await mouse.up();
      await tester.pumpAndSettle();
      expect(order, ['Porto', 'Lisbon', 'Braga']);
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
      for (var i = 0; i < 6; i++) {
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

    testWidgets('run by a long swipe', (tester) async {
      var deleted = 0;
      await show(tester, _swipe(onDelete: () => deleted++));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Budget review')),
      );
      for (var i = 0; i < 16; i++) {
        await finger.moveBy(const Offset(-20, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(deleted, 1);
    });
  });

  testWidgets('a pull refreshes a list, and a disc turns meanwhile', (
    tester,
  ) async {
    final done = Completer<void>();
    var refreshed = 0;
    await show(
      tester,
      SizedBox(
        height: 300,
        child: SpectrumRefreshIndicator(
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
    await finger.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(refreshed, 1);
    expect(find.byType(SpectrumProgressCircle), findsOneWidget);
    done.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SpectrumSurface), findsNothing);
  });

  group('scroll area', () {
    testWidgets('scrolls by its bar', (tester) async {
      late ScrollController scroll;
      await show(tester, _Scroll(onController: (value) => scroll = value));
      final box = tester.getRect(find.byType(SpectrumScrollArea));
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
                              of: find.byType(SpectrumFocusFrame),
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
    testWidgets('is dragged by its grip', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(const SizedBox());
        double? share;
        await show(
          tester,
          _split(onChanged: (value) => share = value),
          direction: direction,
        );
        final mouse = await tester.startGesture(
          tester.getCenter(find.byType(SpectrumSplitView)),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();
        await mouse.moveBy(const Offset(40, 0));
        await tester.pump(const Duration(milliseconds: 200));
        await mouse.up();
        await tester.pumpAndSettle();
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
      await tester.fling(find.text('Room 0'), const Offset(-200, 0), 900);
      await tester.pumpAndSettle();
      expect(pages.last, 1);
      await tester.tap(find.byType(SpectrumActionButton).last);
      await tester.pumpAndSettle();
      expect(pages.last, 2);
      await tester.tap(find.byType(SpectrumActionButton).first);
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
        final page = tester.getRect(find.byType(SpectrumChatBubble));
        final mine = tester.getRect(find.byType(SpectrumSurface));
        expect(ltr ? mine.right : mine.left, ltr ? page.right : page.left);
        expect(mine.width, lessThanOrEqualTo(page.width * 0.8 + 0.5));
        await show(
          tester,
          _bubble(side: SpectrumChatSide.incoming),
          direction: direction,
        );
        final theirs = tester.getRect(find.byType(SpectrumSurface));
        expect(ltr ? theirs.left : theirs.right, ltr ? page.left : page.right);
        expect(find.text('Maya Reed'), findsOneWidget);
      }
    });

    testWidgets('is sent again by its button', (tester) async {
      var again = 0;
      await show(
        tester,
        _bubble(status: SpectrumChatStatus.failed, onRetry: () => again++),
      );
      expect((await colour(tester)).most, greaterThan(60));
      await tester.tap(find.byType(SpectrumLink));
      expect(again, 1);
      await _keys(tester, const [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.enter,
      ]);
      expect(again, 2);
    });
  });
}
