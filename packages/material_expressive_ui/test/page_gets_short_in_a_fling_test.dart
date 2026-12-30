import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

/// A page's content may get short while the page still runs.
void main() {
  for (final collapsing in [false, true]) {
    for (final drag in [-60.0, 60.0]) {
      testWidgets('a page gets short in the middle of a fling '
          '${drag < 0 ? 'down' : 'up'} it, a large bar that '
          '${collapsing ? 'collapses' : 'stays'} over it', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(400, 500);
        addTearDown(tester.view.reset);
        Future<void> show(double high) => tester.pumpWidget(
          ExpressiveApp(
            home: ExpressiveScaffold(
              topBar: ExpressiveAppBar(
                title: const Text('Orders'),
                size: ExpressiveAppBarSize.large,
                collapsing: collapsing,
              ),
              body: SizedBox(height: high, width: 100),
            ),
          ),
        );
        await show(1600);
        await tester.pumpAndSettle();
        final page = find.byType(Scrollable).first;
        if (drag > 0) {
          await tester.drag(page, const Offset(0, -400));
          await tester.pumpAndSettle();
        }
        await tester.fling(page, Offset(0, drag), 250);
        await tester.pump(const Duration(milliseconds: 16));
        await show(40);
        expect(tester.takeException(), isNull);
        await tester.pumpAndSettle();
        expect(tester.state<ScrollableState>(page).position.pixels, 0);
      }, variant: const TargetPlatformVariant({TargetPlatform.android}));
    }
  }
}
