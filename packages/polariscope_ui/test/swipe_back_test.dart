// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> push(
    WidgetTester tester, {
    bool canPop = true,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      PolariscopeApp(
        navigatorKey: navigator,
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: const Center(child: Text('The list')),
      ),
    );
    navigator.currentState!.push(
      PolariscopePageRoute<void>(
        builder: (_) => PopScope(
          canPop: canPop,
          child: const Center(child: Text('The task')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('The task'), findsOneWidget);
  }

  testWidgets('a swipe from the start edge goes back', (tester) async {
    await push(tester);
    final before = tester.getCenter(find.text('The task')).dx;
    final finger = await tester.startGesture(const Offset(4, 420));
    await finger.moveBy(const Offset(40, 0));
    await finger.moveBy(const Offset(160, 0));
    await tester.pump();
    // The page goes with the finger.
    expect(
      tester.getCenter(find.text('The task')).dx,
      closeTo(before + 200, 1),
    );
    await finger.moveBy(const Offset(80, 0));
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('The task'), findsNothing);
    expect(find.text('The list'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('from the right edge where the words run from right to left', (
    tester,
  ) async {
    await push(tester, direction: TextDirection.rtl);
    await tester.flingFrom(const Offset(398, 420), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('The task'), findsNothing);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('a page that may not be left stays', (tester) async {
    await push(tester, canPop: false);
    await tester.flingFrom(const Offset(4, 420), const Offset(300, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('The task'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('no swipe on Android, which has its own', (tester) async {
    await push(tester);
    await tester.flingFrom(const Offset(4, 420), const Offset(300, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('The task'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));
}
