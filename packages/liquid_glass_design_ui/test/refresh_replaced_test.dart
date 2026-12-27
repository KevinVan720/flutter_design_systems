import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// An app may show something else in the list's place while it refreshes: a loading page, or a new list. The finger that pulled is still down.
void main() {
  late ScrollController scroll;
  late List<Completer<void>> runs;
  setUp(() {
    scroll = ScrollController();
    runs = [];
  });
  tearDown(() => scroll.dispose());

  Widget rows(Key key) => ListView(
    key: key,
    controller: scroll,
    physics: const GlassBouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    children: [
      for (var i = 0; i < 30; i++) SizedBox(height: 70, child: Text('Row $i')),
    ],
  );

  // [whole]: the control goes with the list; else only the list in it, for a page that doesn't scroll or, with [list], for another list.
  Future<void> show(WidgetTester t, {bool whole = false, bool list = false}) {
    t.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var loading = false, made = 0;
    return t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(440, 956),
            padding: EdgeInsets.only(top: 62),
          ),
          child: StatefulBuilder(
            builder: (context, redraw) {
              Widget shown() => loading && !list
                  ? const Center(child: Text('Loading'))
                  : rows(ValueKey(made));
              if (whole && loading) return shown();
              return GlassRefreshControl(
                onRefresh: () async {
                  final run = Completer<void>();
                  runs.add(run);
                  redraw(() {
                    loading = true;
                    made++;
                  });
                  await run.future;
                  redraw(() {
                    loading = false;
                    made++;
                  });
                },
                child: shown(),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> rest(WidgetTester t) async {
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  for (final (name, whole, list) in const [
    ('the control and its list', true, false),
    ('the list, for a page that does not scroll', false, false),
    ('the list, for another', false, true),
  ]) {
    testWidgets(
      'a pull whose refresh replaces $name ends quietly, twice over',
      (t) async {
        await show(t, whole: whole, list: list);
        for (var turn = 0; turn < 2; turn++) {
          // Fast, and further than the refresh needs, as a thrown finger.
          final g = await t.startGesture(const Offset(200, 250));
          for (var i = 0; i < 11; i++) {
            await g.moveBy(const Offset(0, 45));
            await t.pump(const Duration(milliseconds: 16));
          }
          expect(runs, hasLength(turn + 1));
          await g.up();
          await rest(t);
          expect(t.takeException(), isNull);
          runs.last.complete();
          await rest(t);
          expect(t.takeException(), isNull);
          expect(find.text('Row 0'), findsOneWidget);
          expect(scroll.offset, moreOrLessEquals(0, epsilon: .01));
        }
      },
    );
  }

  testWidgets(
    'another list in its place is held down till the refresh is done',
    (t) async {
      await show(t, list: true);
      final g = await t.startGesture(const Offset(200, 250));
      for (var i = 0; i < 11; i++) {
        await g.moveBy(const Offset(0, 45));
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await rest(t);
      expect(scroll.offset, moreOrLessEquals(-60, epsilon: .01));
      runs.single.complete();
      await rest(t);
      expect(scroll.offset, moreOrLessEquals(0, epsilon: .01));
    },
  );
}
