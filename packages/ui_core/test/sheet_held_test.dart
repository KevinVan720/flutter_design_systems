// Sheets that close, or are covered, while a finger holds them: Back, the app
// or a route over them, before the finger lets go.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A route as an app's list of pages shows it.
class _RoutePage extends Page<void> {
  const _RoutePage(this.route);

  final ModalRoute<void> Function(RouteSettings? settings) route;

  @override
  Route<void> createRoute(BuildContext context) => route(this);
}

void main() {
  const content = SizedBox(height: 300, child: Center(child: Text('in it')));
  final sheets =
      <String, (Offset, ModalRoute<void> Function(RouteSettings? settings))>{
        'a side sheet': (
          const Offset(1, 0),
          (settings) => RawSideSheetRoute<void>(
            settings: settings,
            builder: (_, _) => content,
          ),
        ),
        'a bottom sheet': (
          const Offset(0, 1),
          (settings) => RawBottomSheetRoute<void>(
            settings: settings,
            builder: (_, _) => content,
          ),
        ),
      };

  PageRoute<void> page(String name, [VoidCallback? onTap]) =>
      PageRouteBuilder<void>(
        pageBuilder: (context, _, _) => Align(
          alignment: Alignment.topLeft,
          child: RawButton(
            onPressed: onTap ?? () {},
            builder: (context, states, _) => Text(name),
          ),
        ),
      );

  // A finger on the sheet that moves it [by] in 50 ms, and stays.
  Future<TestGesture> hold(WidgetTester tester, Offset by) async {
    final finger = await tester.startGesture(
      tester.getCenter(find.text('in it')),
    );
    for (var i = 1; i <= 5; i++) {
      await finger.moveBy(by / 5, timeStamp: Duration(milliseconds: 10 * i));
    }
    await tester.pump(const Duration(milliseconds: 50));
    return finger;
  }

  for (final MapEntry(key: name, value: (away, sheet)) in sheets.entries) {
    group('$name held by a finger:', () {
      late NavigatorState navigator;
      late int taps;

      // A second page over the first, and the sheet over both.
      Future<ModalRoute<void>> open(WidgetTester tester) async {
        taps = 0;
        await tester.pumpWidget(harness(const Text('first')));
        navigator = tester.state(find.byType(Navigator));
        unawaited(navigator.push(page('second', () => taps++)));
        await tester.pumpAndSettle();
        final route = sheet(null);
        unawaited(navigator.push(route));
        await tester.pumpAndSettle();
        return route;
      }

      testWidgets('popped, it goes, and does not come back', (tester) async {
        await open(tester);
        final finger = await hold(tester, away * 30);
        expect(navigator.userGestureInProgress, isTrue);
        navigator.pop();
        await tester.pumpAndSettle();
        expect(find.text('in it'), findsNothing);
        expect(navigator.userGestureInProgress, isFalse);
        await finger.up();
        await tester.pumpAndSettle();
        expect(find.text('in it'), findsNothing);
        await tester.tap(find.text('second'));
        expect(taps, 1);
      });

      testWidgets('popped under a fast finger, the page below stays', (
        tester,
      ) async {
        await open(tester);
        final finger = await hold(tester, away * 200);
        navigator.pop();
        await tester.pump(const Duration(milliseconds: 10));
        await finger.up(timeStamp: const Duration(milliseconds: 60));
        await tester.pumpAndSettle();
        expect(find.text('in it'), findsNothing);
        expect(find.text('second'), findsOne);
      });

      testWidgets('a route that comes over it stays, and so does the sheet', (
        tester,
      ) async {
        final route = await open(tester);
        final finger = await hold(tester, away * 200);
        unawaited(navigator.push(page('alert')));
        await tester.pumpAndSettle();
        await finger.up(timeStamp: const Duration(milliseconds: 60));
        await tester.pumpAndSettle();
        expect(find.text('alert'), findsOne);
        navigator.pop();
        await tester.pumpAndSettle();
        expect(find.text('in it'), findsOne);
        expect(route.animation!.value, 1, reason: 'open again');
        expect(navigator.userGestureInProgress, isFalse);
      });

      testWidgets('taken away at once, its drag is over', (tester) async {
        final route = await open(tester);
        final finger = await hold(tester, away * 30);
        navigator.removeRoute(route);
        await tester.pumpAndSettle();
        await finger.up();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('second'), findsOne);
        expect(navigator.userGestureInProgress, isFalse);
      });

      testWidgets('out of the app\'s list of pages, it goes under the finger', (
        tester,
      ) async {
        final here = GlobalKey<NavigatorState>();
        final shown = ValueNotifier(true);
        addTearDown(shown.dispose);
        await tester.pumpWidget(
          harness(
            ValueListenableBuilder(
              valueListenable: shown,
              builder: (context, isShown, _) => Navigator(
                key: here,
                pages: [
                  _RoutePage(
                    (settings) => PageRouteBuilder<void>(
                      settings: settings,
                      pageBuilder: (context, _, _) => const Text('page'),
                    ),
                  ),
                  if (isShown) _RoutePage(sheet),
                ],
                onDidRemovePage: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final finger = await hold(tester, away * 30);
        expect(here.currentState!.userGestureInProgress, isTrue);
        shown.value = false;
        await tester.pump();
        // The navigator takes no finger away here: it moves on.
        await finger.moveBy(-away * 10);
        await tester.pumpAndSettle();
        await finger.moveBy(-away * 10);
        await finger.up();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('in it'), findsNothing);
        expect(find.text('page'), findsOne);
        expect(here.currentState!.userGestureInProgress, isFalse);
      });

      testWidgets('after a back that closed something in it, a drag works as '
          'before', (tester) async {
        final route = await open(tester);
        final scope = FocusScope.of(tester.element(find.text('in it')));
        route.addLocalHistoryEntry(LocalHistoryEntry());
        navigator.pop();
        await tester.pumpAndSettle();
        expect(find.text('in it'), findsOne);
        expect(scope.hasFocus, isTrue, reason: 'the focus stays in the sheet');
        final finger = await hold(tester, away * 30);
        await tester.pump(const Duration(seconds: 1));
        await finger.up();
        await tester.pumpAndSettle();
        expect(route.animation!.value, 1);
        await tester.timedDrag(
          find.text('in it'),
          away * 250,
          const Duration(milliseconds: 300),
        );
        await tester.pumpAndSettle();
        expect(find.text('in it'), findsNothing);
      });
    });
  }
}
