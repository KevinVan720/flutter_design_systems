// Lists and panes in a page: something round them measures them, scrolls them
// or changes what they hold.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/browser_menu.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class _Counted extends StatefulWidget {
  const _Counted();

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  static int made = 0;

  @override
  void initState() {
    super.initState();
    made++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 40);
}

void main() {
  testWidgets('RawDataTable: an edited row keeps the state of its cells', (
    tester,
  ) async {
    for (final hasDetail in [false, true]) {
      final controller = RawDataTableController<(int, String)>(
        rows: const [(1, 'a'), (2, 'b')],
        rowKey: (row) => row.$1,
        columns: const [RawDataColumn(id: 'name', label: 'Name')],
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        harness(
          RawDataTable<(int, String)>(
            key: ValueKey(hasDetail),
            controller: controller,
            headerBuilder: (_, column, _, _) => Text(column.label),
            cellBuilder: (_, _, _) => const _Counted(),
            rowBuilder: (_, _, cells) => cells.single,
            detailBuilder: hasDetail ? (_, row) => Text(row.$2) : null,
          ),
        ),
      );
      final made = _CountedState.made;
      controller.rows = const [(1, 'a'), (2, 'b, edited')];
      await tester.pump();
      expect(_CountedState.made, made);
      // In another order too.
      controller.rows = const [(2, 'b, edited'), (1, 'a')];
      await tester.pump();
      expect(_CountedState.made, made);
    }
  });

  testWidgets('RawReorderableList: a screen reader has a row that reaches past '
      'the list whole', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: 200,
              child: RawReorderableList<int>(
                items: const [1, 2],
                shrinkWrap: true,
                labelOf: (item) => '$item',
                onReorder: (_, _) {},
                itemBuilder: (_, item, _) => SizedBox(
                  height: 40,
                  child: OverflowBox(
                    minWidth: 224,
                    maxWidth: 224,
                    child: Semantics(
                      container: true,
                      label: 'Row $item',
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSemantics(find.bySemanticsLabel('Row 2')).rect.width, 224);
    semantics.dispose();
  });

  group('RawReorderableList', () {
    late List<int> items;
    Widget list({ScrollController? controller}) => StatefulBuilder(
      builder: (context, setState) => RawReorderableList<int>(
        items: items,
        shrinkWrap: true,
        controller: controller,
        labelOf: (item) => '$item',
        onReorder: (from, to) =>
            setState(() => items.insert(to, items.removeAt(from))),
        itemBuilder: (_, item, _) =>
            SizedBox(height: 40, child: Text('item $item')),
      ),
    );
    setUp(() => items = [for (var i = 0; i < 40; i++) i]);

    Future<TestGesture> hold(WidgetTester tester, String item) async {
      final finger = await tester.startGesture(
        tester.getCenter(find.text(item)),
      );
      await tester.pump(const Duration(seconds: 1));
      return finger;
    }

    testWidgets('an item held at the edge scrolls the page', (tester) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(
        harness(
          SingleChildScrollView(
            controller: page,
            child: Column(children: [const SizedBox(height: 100), list()]),
          ),
        ),
      );
      final finger = await hold(tester, 'item 1');
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(const Offset(0, 44));
        await tester.pump(const Duration(milliseconds: 16));
      }
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(page.offset, greaterThan(100));
      final at = tester.getTopLeft(find.text('item 1')).dy;
      await finger.up();
      await tester.pumpAndSettle();
      // It drops where it was held, among those that came by.
      expect(items.indexOf(1), greaterThan(15));
      expect(
        tester.getTopLeft(find.text('item 1')).dy,
        // The list takes the row's new place a row or two behind the page.
        moreOrLessEquals(at, epsilon: 90),
      );
    });

    // A browser has no menu for a node's custom actions.
    testWidgets('in a browser a screen reader finds a button for each move', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      RawBrowserMenu.onWeb = true;
      addTearDown(() => RawBrowserMenu.onWeb = kIsWeb);
      items = [0, 1, 2];
      await tester.pumpWidget(harness(list()));
      List<SemanticsNode> buttons() =>
          find.semantics.byFlag(SemanticsFlag.isButton).evaluate().toList();
      expect(
        [for (final button in buttons()) button.label],
        [
          'Move down',
          'Move to the end',
          'Move to the start',
          'Move up',
          'Move down',
          'Move to the end',
          'Move to the start',
          'Move up',
        ],
      );
      Future<void> press(int button) async {
        final node = buttons()[button];
        node.owner!.performAction(node.id, SemanticsAction.tap);
        await tester.pumpAndSettle();
      }

      await press(0);
      expect(items, [1, 0, 2]);
      await press(6);
      expect(items, [2, 1, 0]);
      await press(1);
      expect(items, [1, 0, 2]);
      await press(3);
      expect(items, [0, 1, 2]);
      handle.dispose();
    });

    // What is to come into view inside it: the page shows it.
    group('in a page', () {
      final page = ScrollController();
      tearDownAll(page.dispose);

      Widget rows(
        Widget Function(int item) row, {
        double before = 200,
        double after = 900,
        bool slivers = false,
      }) {
        final list = StatefulBuilder(
          builder: (context, setState) => RawReorderableList<int>(
            items: items,
            shrinkWrap: true,
            labelOf: (item) => '$item',
            padding: const EdgeInsets.only(top: 12),
            onReorder: (from, to) =>
                setState(() => items.insert(to, items.removeAt(from))),
            itemBuilder: (_, item, _) => SizedBox(height: 40, child: row(item)),
          ),
        );
        return slivers
            ? CustomScrollView(
                controller: page,
                slivers: [
                  SliverToBoxAdapter(child: SizedBox(height: before)),
                  SliverPadding(
                    padding: const EdgeInsets.all(8),
                    sliver: SliverToBoxAdapter(child: list),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: after)),
                ],
              )
            : SingleChildScrollView(
                controller: page,
                child: Column(
                  children: [
                    SizedBox(height: before),
                    list,
                    SizedBox(height: after),
                  ],
                ),
              );
      }

      Widget button(int item) =>
          RawButton(onPressed: () {}, builder: (_, _, _) => Text('item $item'));

      Rect at(WidgetTester tester, int item) => tester.getRect(
        find.ancestor(
          of: find.text('item $item'),
          matching: find.byWidgetPredicate(
            (w) => w is SizedBox && w.height == 40,
          ),
        ),
      );

      for (final slivers in [false, true]) {
        final kind = slivers ? 'slivers' : 'a box';
        testWidgets('ensureVisible shows an item, $kind', (tester) async {
          await tester.pumpWidget(harness(rows(button, slivers: slivers)));
          final view = tester.getSize(find.byType(WidgetsApp));
          for (final item in [30, 2, 20]) {
            for (final (alignment, y) in [
              (0.0, 0.0),
              (0.5, (view.height - 40) / 2),
              (1.0, view.height - 40),
            ]) {
              Scrollable.ensureVisible(
                tester.element(
                  find.ancestor(
                    of: find.text('item $item'),
                    matching: find.byType(RawButton),
                  ),
                ),
                alignment: alignment,
              ).ignore();
              await tester.pumpAndSettle();
              final most = page.position.maxScrollExtent;
              if (page.offset > 0 && page.offset < most) {
                expect(at(tester, item).top, moreOrLessEquals(y));
              }
              expect(find.text('item $item').hitTestable(), findsOne);
            }
          }
        });

        testWidgets('Tab shows an item, $kind', (tester) async {
          await tester.pumpWidget(harness(rows(button, slivers: slivers)));
          for (var item = 0; item < 30; item++) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pumpAndSettle();
            expect(
              find.text('item $item').hitTestable(),
              findsOne,
              reason: '$item',
            );
          }
          expect(page.offset, greaterThan(500));
          page.jumpTo(page.position.maxScrollExtent);
          await tester.pump();
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.pumpAndSettle();
          expect(find.text('item 28').hitTestable(), findsOne);
        });

        testWidgets('a screen reader shows an item, $kind', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            harness(
              rows(
                (item) => Semantics(container: true, child: Text('item $item')),
                slivers: slivers,
                // Near enough for the page to tell of it.
                before: 480,
              ),
            ),
          );
          final node = tester.getSemantics(find.text('item 5'));
          node.owner!.performAction(node.id, SemanticsAction.showOnScreen);
          await tester.pumpAndSettle();
          expect(find.text('item 5').hitTestable(), findsOne);
          handle.dispose();
        });
      }

      testWidgets('a text field shows itself over the keyboard', (
        tester,
      ) async {
        items = [0, 1, 2];
        final node = FocusNode();
        final text = TextEditingController(text: 'words');
        addTearDown(node.dispose);
        addTearDown(text.dispose);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          harness(
            Builder(
              builder: (context) => Padding(
                padding: MediaQuery.viewInsetsOf(context),
                child: rows(
                  (item) => item < 2
                      ? Text('item $item')
                      : Align(
                          alignment: Alignment.topLeft,
                          child: EditableText(
                            controller: text,
                            focusNode: node,
                            style: const TextStyle(fontSize: 14),
                            cursorColor: const Color(0xFF000000),
                            backgroundCursorColor: const Color(0xFF000000),
                          ),
                        ),
                  before: 440,
                ),
              ),
            ),
          ),
        );
        expect(tester.getRect(find.byType(EditableText)).top, 532);
        await tester.showKeyboard(find.byType(EditableText));
        tester.view.viewInsets = FakeViewPadding(
          bottom: 300 * tester.view.devicePixelRatio,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byType(EditableText)).bottom,
          lessThanOrEqualTo(300),
        );
        // Typed on after the page has gone elsewhere.
        page.jumpTo(700);
        await tester.pump();
        tester.testTextInput.enterText('other words');
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byType(EditableText)).top,
          inInclusiveRange(0, 280),
        );
      });

      testWidgets('in a sheet the sheet shows an item', (tester) async {
        await tester.pumpWidget(harness(const SizedBox.expand()));
        Navigator.of(tester.element(find.byType(SizedBox)))
            .push(
              RawBottomSheetRoute<void>(
                builder: (_, _) =>
                    SizedBox(height: 300, child: rows(button, before: 100)),
              ),
            )
            .ignore();
        await tester.pumpAndSettle();
        for (var item = 0; item < 12; item++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(find.text('item $item').hitTestable(), findsOne);
        }
        expect(page.offset, greaterThan(200));
        expect(
          Focus.of(tester.element(find.text('item 11'))).hasPrimaryFocus,
          isTrue,
        );
      });

      testWidgets('that scrolls in another page, both show an item', (
        tester,
      ) async {
        final outer = ScrollController();
        addTearDown(outer.dispose);
        await tester.pumpWidget(
          harness(
            SingleChildScrollView(
              controller: outer,
              child: Column(
                children: [
                  const SizedBox(height: 700),
                  SizedBox(height: 300, child: rows(button)),
                  const SizedBox(height: 700),
                ],
              ),
            ),
          ),
        );
        Scrollable.ensureVisible(
          tester.element(find.text('item 12')),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ).ignore();
        await tester.pumpAndSettle();
        expect(page.offset, greaterThan(0));
        expect(outer.offset, greaterThan(0));
        expect(find.text('item 12').hitTestable(), findsOne);
      });

      testWidgets('a row that scrolls sideways in an item shows its own', (
        tester,
      ) async {
        await tester.pumpWidget(
          harness(
            rows(
              (item) => ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < 5; i++)
                    SizedBox(width: 300, child: Text('item $item, $i')),
                ],
              ),
            ),
          ),
        );
        Scrollable.ensureVisible(
          tester.element(find.text('item 20, 3', skipOffstage: false)),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ).ignore();
        await tester.pumpAndSettle();
        expect(find.text('item 20, 3').hitTestable(), findsOne);
        expect(page.offset, greaterThan(0));
      });
    });

    testWidgets('in less height than its items it scrolls itself', (
      tester,
    ) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(
        harness(
          SingleChildScrollView(
            controller: page,
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: list(),
                ),
                const SizedBox(height: 900),
              ],
            ),
          ),
        ),
      );
      await tester.drag(find.text('item 3'), const Offset(0, -120));
      await tester.pumpAndSettle();
      expect(page.offset, 0);
      expect(find.text('item 0').hitTestable(), findsNothing);
    });

    testWidgets('in a page that turns sideways it scrolls no page', (
      tester,
    ) async {
      items = [0, 1, 2];
      final pages = PageController();
      addTearDown(pages.dispose);
      await tester.pumpWidget(
        harness(
          PageView(
            controller: pages,
            children: [
              Column(children: [list()]),
              const Text('Next'),
            ],
          ),
        ),
      );
      final finger = await hold(tester, 'item 0');
      await finger.moveBy(const Offset(0, 30));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(pages.offset, 0);
      await finger.up();
      await tester.pumpAndSettle();
      expect(items, [1, 0, 2]);
    });
  });

  testWidgets('RawSwipeActions: something round it can measure it', (
    tester,
  ) async {
    final done = <String>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: IntrinsicHeight(
            child: IntrinsicWidth(
              child: RawSwipeActions(
                endActions: [
                  RawSwipeAction(
                    label: 'Archive',
                    onPressed: () => done.add('archive'),
                  ),
                ],
                actionBuilder: (_, action, _) => Text(action.label),
                child: const SizedBox(width: 300, height: 48),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final row = find.byType(RawSwipeActions);
    expect(tester.getSize(row), const Size(300, 48));
    // A swipe over most of its width does the first action.
    await tester.timedDrag(
      row,
      const Offset(-220, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(done, ['archive']);
  });

  group('RawSplitView', () {
    testWidgets('in a page that scrolls it is as tall as its taller pane', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          harness(
            textDirection: direction,
            SingleChildScrollView(
              child: RawSplitView(
                initialFraction: 0.25,
                first: const SizedBox(key: ValueKey('first'), height: 100),
                second: const SizedBox(key: ValueKey('second'), height: 200),
                dividerBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final first = tester.getRect(find.byKey(const ValueKey('first')));
        final second = tester.getRect(find.byKey(const ValueKey('second')));
        expect((first.height, second.height), (200, 200));
        expect(first.width, moreOrLessEquals(799 / 4));
        expect(second.width, moreOrLessEquals(799 * 3 / 4));
        expect(first.left < second.left, direction == TextDirection.ltr);
      }
    });

    for (final axis in Axis.values) {
      for (final direction in TextDirection.values) {
        testWidgets('past a limit the divider waits for the mouse, '
            '${axis.name} ${direction.name}', (tester) async {
          final sign = axis == Axis.horizontal && direction == TextDirection.rtl
              ? -1.0
              : 1.0;
          Offset by(double along) => axis == Axis.horizontal
              ? Offset(along * sign, 0)
              : Offset(0, along);
          var fraction = 0.5;
          await tester.pumpWidget(
            harness(
              textDirection: direction,
              Center(
                child: SizedBox.square(
                  dimension: 401,
                  child: RawSplitView(
                    axis: axis,
                    minFirst: 100,
                    minSecond: 100,
                    onChanged: (value) => fraction = value,
                    first: const SizedBox(),
                    second: const SizedBox(),
                    dividerBuilder: (_, _, _) => const SizedBox(),
                  ),
                ),
              ),
            ),
          );
          final mouse = await tester.startGesture(
            tester.getCenter(find.byType(RawSplitView)),
            kind: PointerDeviceKind.mouse,
          );
          Future<void> move(double along) async {
            await mouse.moveBy(by(along));
            await tester.pump();
          }

          await move(-30);
          expect(fraction * 400, moreOrLessEquals(170));
          await move(-150);
          expect(fraction * 400, 100);
          await move(50);
          expect(fraction * 400, 100);
          await move(60);
          expect(fraction * 400, moreOrLessEquals(130));
          await move(300);
          expect(fraction * 400, 300);
          await move(-120);
          expect(fraction * 400, 300);
          await move(-20);
          expect(fraction * 400, moreOrLessEquals(290));
          await mouse.up();
        });
      }
    }
  });

  group('RawRefreshIndicator', () {
    var times = 0;
    Widget refresh(Widget child) => harness(
      Center(
        child: SizedBox.square(
          dimension: 300,
          child: RawRefreshIndicator(
            onRefresh: () async => times++,
            indicatorBuilder: (_, _) => const SizedBox(),
            child: child,
          ),
        ),
      ),
    );
    setUp(() => times = 0);

    for (final physics in const <ScrollPhysics>[
      ClampingScrollPhysics(),
      BouncingScrollPhysics(),
    ]) {
      testWidgets('a reversed list refreshes at its top, '
          '${physics.runtimeType}', (tester) async {
        for (final (isAtTop, by, expected) in [
          (true, 250.0, 1),
          (true, -250.0, 0),
          (false, -250.0, 0),
          (false, 100.0, 0),
        ]) {
          times = 0;
          final controller = ScrollController();
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            refresh(
              ListView(
                controller: controller,
                reverse: true,
                physics: physics,
                children: [
                  for (var i = 0; i < 20; i++)
                    SizedBox(height: 40, child: Text('$i')),
                ],
              ),
            ),
          );
          if (isAtTop) {
            controller.jumpTo(controller.position.maxScrollExtent);
          }
          await tester.pump();
          await tester.timedDrag(
            find.byType(ListView),
            Offset(0, by),
            const Duration(milliseconds: 500),
          );
          await tester.pumpAndSettle();
          expect(times, expected, reason: 'at the top: $isAtTop, by $by');
          controller.dispose();
        }
      });
    }

    testWidgets('a page with little in it fills its room and refreshes from '
        'below its content', (tester) async {
      await tester.pumpWidget(
        refresh(
          const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: SizedBox(width: 100, height: 50),
          ),
        ),
      );
      final page = tester.getRect(find.byType(Scrollable));
      expect(page.size, const Size(300, 300));
      await tester.timedDragFrom(
        page.center,
        const Offset(0, 140),
        const Duration(milliseconds: 500),
      );
      await tester.pumpAndSettle();
      expect(times, 1);
    });
  });

  // Each of the two round it moves by the same arrows.
  for (final (name, around) in <(String, Widget Function(Widget child))>[
    (
      'an item of a RawRovingFocusGroup',
      (child) => RawRovingFocusGroup(child: _Item(child: child)),
    ),
    (
      'an open section of a RawAccordion',
      (child) => RawAccordion<int>(
        initiallyExpanded: const {1},
        child: RawDisclosure(
          value: 1,
          headerBuilder: (_, _) => const SizedBox(height: 40, width: 200),
          bodyBuilder: (_, _) => child,
        ),
      ),
    ),
  ]) {
    testWidgets('RawSegmentedButton in $name: the arrows choose', (
      tester,
    ) async {
      var chosen = {1};
      await tester.pumpWidget(
        harness(
          around(
            StatefulBuilder(
              builder: (context, setState) => RawSegmentedButton<int>(
                options: const [1, 2, 3],
                selected: chosen,
                onSelectionChanged: (now) => setState(() => chosen = now),
                itemBuilder: (_, option, states) => Text(
                  '$option${states.contains(WidgetState.focused) ? ' <' : ''}',
                ),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 5 && find.text('1 <').evaluate().isEmpty; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      expect(find.text('1 <'), findsOne);
      for (final (key, option) in [
        (LogicalKeyboardKey.arrowRight, 2),
        (LogicalKeyboardKey.end, 3),
        (LogicalKeyboardKey.arrowLeft, 2),
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(chosen, {option});
        expect(find.text('$option <'), findsOne);
      }
    });
  }
}

class _Item extends StatefulWidget {
  const _Item({required this.child});

  final Widget child;

  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawRovingFocusItem(
    focusNode: _node,
    child: Focus(focusNode: _node, child: widget.child),
  );
}
