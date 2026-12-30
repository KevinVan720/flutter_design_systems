import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core/ui_core.dart' show RawBackdropScope;

// The glass over a page as a browser draws it: one blur each where the page
// moves behind it, and none where it stands still.
void main() {
  setUp(() => RawBackdropScope.debugShares = true);
  tearDown(() => RawBackdropScope.debugShares = null);

  testWidgets('a page scrolls under its bar', (t) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 780);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      NothingApp(
        home: NothingScaffold(
          destinations: const [
            NothingDestination(
              icon: NothingIcon(NothingIcons.home),
              label: 'Today',
            ),
            NothingDestination(
              icon: NothingIcon(NothingIcons.check),
              label: 'Tasks',
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: ListView.builder(
            itemCount: 60,
            itemBuilder: (context, i) =>
                SizedBox(height: 40, child: Text('$i')),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final page = t.state<ScrollableState>(find.byType(Scrollable).first);
    for (var i = 0; i < 3; i++) {
      page.position.jumpTo(20.0 + 20 * i);
      await t.pump();
      final cost = RawBackdropScope.debugFrame;
      expect((cost.blurs, cost.alone), (1, 0));
    }
    // Once the page has rested for long.
    await t.pump(const Duration(seconds: 5));
    for (var i = 0; i < 6; i++) {
      t.binding.scheduleFrame();
      await t.pump(const Duration(milliseconds: 16));
    }
    final still = RawBackdropScope.debugFrame;
    expect((still.blurs, still.alone), (0, 0));
  });
}
