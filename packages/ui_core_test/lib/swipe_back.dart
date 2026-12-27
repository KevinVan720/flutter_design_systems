/// Tests a design system runs on its page route: on an iPhone a finger from the
/// screen's start edge takes the page back.
///
/// ```dart
/// testSwipeBack(
///   app: PlannerApp.new,
///   route: (builder) => PlannerPageRoute<void>(builder: builder),
/// );
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

/// Tests that a page of the design system goes back under a finger as an
/// iPhone's own pages do.
///
/// [app] is the constructor of the design system's app, [route] makes its page
/// route.
///
/// The page goes with the finger from the screen's start edge, the right one
/// where the words run from right to left, and the one under it is there when
/// the finger is let go past the middle. A page that may not be left
/// ([PopScope.canPop]) stays. So it does on an iPhone and where
/// [RawPlatformScope] says that the app stands on one, as a preview does; on
/// Android, whose own gesture goes back, nothing moves. A design system that
/// follows a phone where a page of the app's own goes back under a finger too
/// says so with [onAndroid]: there the swipe goes back as well, in the way that
/// phone's pages do.
void testSwipeBack({
  required Widget Function({
    GlobalKey<NavigatorState>? navigatorKey,
    TransitionBuilder? builder,
    Widget? home,
  })
  app,
  required Route<void> Function(WidgetBuilder builder) route,
  bool onAndroid = false,
}) {
  const iPhone = TargetPlatformVariant({TargetPlatform.iOS});
  const android = TargetPlatformVariant({TargetPlatform.android});

  Future<void> push(
    WidgetTester tester, {
    bool canPop = true,
    TextDirection direction = TextDirection.ltr,
    TargetPlatform? told,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final navigator = GlobalKey<NavigatorState>();
    final whole = app(
      navigatorKey: navigator,
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: const Center(child: Text('The list')),
    );
    await tester.pumpWidget(
      told == null ? whole : RawPlatformScope(platform: told, child: whole),
    );
    final shown = navigator.currentState!.push(
      route(
        (_) => PopScope(
          canPop: canPop,
          child: const Center(child: Text('The task')),
        ),
      ),
    );
    shown.ignore();
    await tester.pumpAndSettle();
    expect(find.text('The task'), findsOneWidget);
  }

  Future<void> follows(WidgetTester tester) async {
    final before = tester.getCenter(find.text('The task')).dx;
    final finger = await tester.startGesture(const Offset(4, 420));
    await finger.moveBy(const Offset(40, 0));
    await finger.moveBy(const Offset(160, 0));
    await tester.pump();
    expect(
      tester.getCenter(find.text('The task')).dx,
      moreOrLessEquals(before + 200, epsilon: 1),
      reason: 'The page does not go with the finger.',
    );
    await finger.moveBy(const Offset(80, 0));
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('The task'), findsNothing);
    expect(find.text('The list'), findsOneWidget);
  }

  Future<void> fling(WidgetTester tester, double from, double way) async {
    await tester.flingFrom(Offset(from, 420), Offset(way, 0), 1200);
    await tester.pumpAndSettle();
  }

  testWidgets('a swipe from the start edge goes back on an iPhone', (
    tester,
  ) async {
    await push(tester);
    await follows(tester);
  }, variant: iPhone);

  testWidgets('and where the app is told that it stands on one', (
    tester,
  ) async {
    await push(tester, told: TargetPlatform.iOS);
    await follows(tester);
  }, variant: android);

  testWidgets('it starts at the right edge from right to left', (tester) async {
    await push(tester, direction: TextDirection.rtl);
    await fling(tester, 398, -300);
    expect(find.text('The task'), findsNothing);
  }, variant: iPhone);

  testWidgets('a page that may not be left stays under the swipe', (
    tester,
  ) async {
    await push(tester, canPop: false);
    await fling(tester, 4, 300);
    expect(find.text('The task'), findsOneWidget);
  }, variant: iPhone);

  testWidgets(
    onAndroid
        ? 'a swipe goes back on Android too'
        : 'no swipe back on Android, which has its own',
    (tester) async {
      await push(tester);
      await fling(tester, 4, 300);
      expect(find.text('The task'), onAndroid ? findsNothing : findsOneWidget);
    },
    variant: android,
  );
}
