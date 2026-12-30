// A task's thread opens where it stands: the page that holds it stays put
// (the tabs above it stay in view), and a comment that joins the end is
// brought into view.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  group('a thread', () {
    late StintController c;
    setUp(
      () => c = StintController(
        StintRepository(clock: () => studyMorning, latency: Duration.zero),
      ),
    );
    tearDown(() => c.dispose());

    Future<ScrollController> page(WidgetTester tester) async {
      await tester.runAsync(c.refresh);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Widget build() => Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(390, 600)),
          child: ListenableBuilder(
            listenable: c,
            builder: (context, _) => ListView(
              controller: scroll,
              children: [
                // The page's head and its tabs.
                const SizedBox(height: 400),
                TaskThread(
                  model: c,
                  task: 'ST-101',
                  day: (_, name) => Text(name),
                  bubble: (_, item) =>
                      SizedBox(height: 120, child: Text(item.comment.text.$1)),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();
      return scroll;
    }

    testWidgets('opens without moving the page', (tester) async {
      final scroll = await page(tester);
      expect(scroll.offset, 0);
    });

    testWidgets('brings a comment that joins the end into view', (
      tester,
    ) async {
      final scroll = await page(tester);
      await tester.runAsync(() => c.comment('ST-101', 'On my way.'));
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));
      expect(find.text('On my way.'), findsOneWidget);
      final bottom = tester.getBottomLeft(find.text('On my way.')).dy;
      expect(bottom, lessThanOrEqualTo(600));
    });

    group('as a keyboard comes', () {
      Future<ScrollController> thread(WidgetTester tester) async {
        await tester.runAsync(c.refresh);
        tester.view
          ..physicalSize = const Size(390, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) => Padding(
                padding: MediaQuery.viewInsetsOf(context),
                child: SingleChildScrollView(
                  controller: scroll,
                  child: TaskThread(
                    model: c,
                    task: 'ST-101',
                    day: (_, name) => Text(name),
                    bubble: (_, item) => SizedBox(
                      height: 120,
                      child: Text(item.comment.text.$1),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return scroll;
      }

      Future<void> keyboard(WidgetTester tester, List<double> heights) async {
        for (final high in heights) {
          tester.view.viewInsets = FakeViewPadding(bottom: high);
          await tester.pump();
          await tester.pump();
        }
      }

      testWidgets('its end stays in view', (tester) async {
        final scroll = await thread(tester);
        scroll.jumpTo(scroll.position.maxScrollExtent);
        await tester.pump();
        await keyboard(tester, [40, 160, 340]);
        expect(scroll.position.maxScrollExtent, greaterThan(0));
        expect(scroll.offset, scroll.position.maxScrollExtent);
        await keyboard(tester, [200, 0]);
        expect(scroll.offset, scroll.position.maxScrollExtent);
      });

      testWidgets(
        'its end stays in view as the field grows, or what one scrolled to',
        (tester) async {
          final scroll = await thread(tester);
          await keyboard(tester, [340]);
          final end = scroll.position.maxScrollExtent;
          tester.view.physicalSize = const Size(390, 700);
          await tester.pump();
          await tester.pump();
          expect(scroll.position.maxScrollExtent, greaterThan(end + 50));
          expect(scroll.offset, scroll.position.maxScrollExtent);
          await tester.drag(find.byType(TaskThread), const Offset(0, 80));
          await tester.pumpAndSettle();
          final read = scroll.offset;
          expect(read, lessThan(scroll.position.maxScrollExtent - 40));
          tester.view.physicalSize = const Size(390, 690);
          await tester.pump();
          await tester.pump();
          // The page has 10 less, and what stands over the field stays there.
          expect(scroll.offset, moreOrLessEquals(read + 10, epsilon: 1));
        },
      );

      testWidgets('what one reads further up stays over the field', (
        tester,
      ) async {
        final scroll = await thread(tester);
        tester.view.physicalSize = const Size(390, 500);
        await tester.pump();
        expect(scroll.position.maxScrollExtent, greaterThan(60));
        scroll.jumpTo(30);
        await tester.pump();
        await keyboard(tester, [40, 160]);
        expect(scroll.offset, 190);
        await keyboard(tester, [60, 0]);
        expect(scroll.offset, 30);
      });
    });
  });
}
