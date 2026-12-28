// The names of a bar and of a rail are one size. With large text the widest
// alone was made smaller, beside others that had room.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const names = ['Day', 'Projects', 'Chats', 'Needs you', 'Time'];

  Future<void> show(WidgetTester tester, double scale, Widget child) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BrutalApp(
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          child: Align(alignment: Alignment.bottomCenter, child: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final scale in [1.0, 2.0]) {
    for (final (part, child) in [
      (
        'bar',
        BrutalNavigationBar(
          destinations: [
            for (final name in names)
              BrutalDestination(icon: const SizedBox(), label: Text(name)),
          ],
          selectedIndex: 1,
          onDestinationSelected: (_) {},
        ),
      ),
      (
        'rail',
        SizedBox(
          height: 600,
          child: BrutalNavigationRail(
            destinations: [
              for (final name in names)
                BrutalDestination(icon: const SizedBox(), label: Text(name)),
            ],
            selectedIndex: 1,
            onDestinationSelected: (_) {},
          ),
        ),
      ),
    ]) {
      testWidgets('a $part at $scale', (tester) async {
        await show(tester, scale, child);
        final heights = {
          for (final name in names)
            name: tester.getRect(find.text(name.toUpperCase())).height,
        };
        for (final MapEntry(:key, :value) in heights.entries) {
          expect(
            value,
            moreOrLessEquals(heights['Day']!, epsilon: .1),
            reason: key,
          );
        }
      });
    }
  }
}
