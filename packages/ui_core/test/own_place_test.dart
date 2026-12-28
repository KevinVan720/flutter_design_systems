// In a list with a PageStorageKey, Flutter gives the list's place to every
// scroll view inside it. What ui_core scrolls starts at its own place there,
// and comes back to it only with a key of its own.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

/// A long list that remembers its place, with [child] below the fold; scrolled
/// to it as a person scrolls.
Future<void> _scrollTo(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    harness(
      ListView(
        key: const PageStorageKey('list'),
        children: [
          const SizedBox(height: 900),
          child,
          const SizedBox(height: 900),
        ],
      ),
    ),
  );
  for (var i = 0; i < 2; i++) {
    await tester.dragFrom(const Offset(5, 500), const Offset(0, -320));
    await tester.pumpAndSettle();
  }
}

/// Where the scroll view inside [part] stands.
double _place(WidgetTester tester, Finder part, {Axis? axis}) => tester
    .stateList<ScrollableState>(
      find.descendant(
        of: part,
        matching: find.byWidgetPredicate((w) => w is Scrollable),
      ),
    )
    .firstWhere((s) => axis == null || s.position.axis == axis)
    .position
    .pixels;

void main() {
  testWidgets('RawPicker keeps its row', (tester) async {
    final told = <List<int>>[];
    await _scrollTo(
      tester,
      SizedBox(
        width: 200,
        child: RawPicker(
          columns: (_) => [
            RawPickerColumn(itemCount: 30, itemLabel: (row) => 'Row $row'),
          ],
          selection: const [2],
          onChanged: told.add,
          itemExtent: 40,
          itemBuilder: (_, item) => Text(item.label),
        ),
      ),
    );
    expect(_place(tester, find.byType(RawPicker)), 2 * 40);
    expect(told, isEmpty);
  });

  testWidgets('RawCarousel starts at its first slide', (tester) async {
    late RawCarouselDetails details;
    await _scrollTo(
      tester,
      SizedBox(
        height: 200,
        child: RawCarousel(
          itemCount: 4,
          itemBuilder: (_, index) => Text('Slide $index'),
          layoutBuilder: (_, slides, now) {
            details = now;
            return slides;
          },
        ),
      ),
    );
    expect(find.text('Slide 0').hitTestable(), findsOne);
    expect(details.page, 0);
  });

  for (final loop in [false, true]) {
    testWidgets('RawCarousel with a PageStorageKey comes back to its slide, '
        'and says so (loop: $loop)', (tester) async {
      late RawCarouselDetails details;
      final controllers = <RawCarouselController>[];
      Future<void> show({required bool there}) async {
        if (there) controllers.add(RawCarouselController());
        await tester.pumpWidget(
          harness(
            PageStorage(
              bucket: _bucket,
              child: SizedBox(
                width: 400,
                height: 300,
                child: there
                    ? RawCarousel(
                        key: PageStorageKey('photos $loop'),
                        controller: controllers.last,
                        loop: loop,
                        itemCount: 4,
                        itemBuilder: (_, index) => Text('Slide $index'),
                        layoutBuilder: (_, slides, now) {
                          details = now;
                          return slides;
                        },
                      )
                    : null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await show(there: true);
      await tester.fling(find.text('Slide 0'), const Offset(-200, 0), 800);
      await tester.pumpAndSettle();
      expect(details.page, 1);
      await show(there: false);
      await show(there: true);
      expect(find.text('Slide 1').hitTestable(), findsOne);
      expect(details.page, 1);
      expect(details.position.value, 1);
      expect(controllers.last.page, 1);
      await tester.pumpWidget(const SizedBox());
      for (final controller in controllers) {
        controller.dispose();
      }
    });
  }

  testWidgets('a scrolling RawTabBar starts at its first tab, and a '
      'RawTabBarView at the page of its controller', (tester) async {
    final tabs = RawTabController(length: 12, vsync: tester);
    addTearDown(tabs.dispose);
    await _scrollTo(
      tester,
      Column(
        children: [
          RawTabBar(
            controller: tabs,
            isScrollable: true,
            tabs: [for (var i = 0; i < 12; i++) RawTab(label: 'Tab $i')],
            tabBuilder: (_, tab, _) =>
                SizedBox(width: 200, height: 48, child: Text(tab.label)),
          ),
          SizedBox(
            height: 100,
            child: RawTabBarView(
              controller: tabs,
              children: [for (var i = 0; i < 12; i++) Text('Page $i')],
            ),
          ),
        ],
      ),
    );
    expect(_place(tester, find.byType(RawTabBar)), 0);
    expect(find.text('Page 0').hitTestable(), findsOne);
  });

  testWidgets('a RawCodeBlock starts at the start of its lines', (
    tester,
  ) async {
    await _scrollTo(
      tester,
      SizedBox(
        width: 200,
        child: RawCodeBlock(
          lines: RawCodeLine.of('flutter pub add ui_core ' * 20),
          textStyle: const TextStyle(fontSize: 14),
          builder: (_, _, child) => child,
        ),
      ),
    );
    expect(_place(tester, find.byType(RawCodeBlock), axis: Axis.horizontal), 0);
  });

  testWidgets('a RawBoard and its columns start at their first cards', (
    tester,
  ) async {
    await _scrollTo(
      tester,
      SizedBox(
        height: 300,
        child: RawBoard<String>(
          columns: [
            for (var c = 0; c < 6; c++)
              RawBoardColumn(
                id: c,
                label: 'Column $c',
                items: [for (var i = 0; i < 30; i++) 'Card $c.$i'],
              ),
          ],
          labelOf: (item) => item,
          columnBuilder: (_, _, cards) => cards,
          itemBuilder: (_, item, _) => SizedBox(height: 40, child: Text(item)),
        ),
      ),
    );
    expect(find.text('Card 0.0').hitTestable(), findsOne);
  });

  testWidgets(
    'a RawBoard with a PageStorageKey comes back as it was left, each '
    'column by itself; one that got shorter stands at its end',
    (tester) async {
      final bucket = PageStorageBucket();
      var cards = 30;
      Future<void> show({required bool there, Key? key}) async {
        await tester.pumpWidget(
          harness(
            PageStorage(
              bucket: bucket,
              child: SizedBox(
                width: 600,
                height: 300,
                child: there
                    ? RawBoard<String>(
                        key: key,
                        columns: [
                          for (var c = 0; c < 6; c++)
                            RawBoardColumn(
                              id: c,
                              label: 'Column $c',
                              items: [
                                for (var i = 0; i < cards; i++) 'Card $c.$i',
                              ],
                            ),
                        ],
                        labelOf: (item) => item,
                        columnBuilder: (_, _, cards) => cards,
                        itemBuilder: (_, item, _) =>
                            SizedBox(height: 40, child: Text(item)),
                      )
                    : null,
              ),
            ),
          ),
        );
      }

      // The board's own, then each column's that is built.
      List<double> places() => [
        for (final list in tester.stateList<ScrollableState>(
          find.byType(Scrollable),
        ))
          list.position.pixels,
      ];
      Future<void> scroll() async {
        final lists = tester
            .stateList<ScrollableState>(find.byType(Scrollable))
            .toList();
        for (final (i, list) in lists.indexed) {
          list.position.jumpTo(100.0 * (i + 1));
        }
        await tester.pumpAndSettle();
      }

      await show(there: true);
      await scroll();
      await show(there: false);
      await show(there: true);
      expect(
        places(),
        everyElement(0),
        reason: 'without a key nothing is kept',
      );

      const key = PageStorageKey('board');
      await show(there: false);
      await show(there: true, key: key);
      await scroll();
      final left = places();
      expect(left.take(3), [100, 200, 300]);
      await show(there: false);
      await show(there: true, key: key);
      expect(places(), left, reason: 'from the first frame');

      await show(there: false);
      cards = 16;
      await show(there: true, key: key);
      for (var i = 0; i < 10; i++) {
        final columns = tester
            .stateList<ScrollableState>(find.byType(Scrollable))
            .skip(1)
            .map((list) => list.position);
        for (final (c, column) in columns.indexed) {
          expect(column.maxScrollExtent, inExclusiveRange(0, 300));
          expect(
            column.pixels,
            closeTo(math.min(left[c + 1], column.maxScrollExtent), .01),
          );
        }
        await tester.pump(const Duration(milliseconds: 16));
      }
    },
  );

  testWidgets('the list of a RawCombobox opens at its first option', (
    tester,
  ) async {
    await _scrollTo(
      tester,
      SizedBox(
        width: 300,
        height: 48,
        child: RawCombobox<String>(
          options: [for (var i = 0; i < 60; i++) 'Option $i'],
          fieldBuilder: (_, field) => plainField(
            controller: field.controller,
            focusNode: field.focusNode,
          ),
          optionBuilder: (_, option, _) =>
              SizedBox(height: 40, child: Text(option)),
        ),
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.text('Option 0').hitTestable(), findsOne);
  });
}

final _bucket = PageStorageBucket();
