// The names of a bar and of a rail are one size. With large text the widest
// alone was made smaller, beside others that had room.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const names = ['Day', 'Projects', 'Chats', 'Needs you', 'Time'];

  // A screen reader hears more in one of them: its words are in a span.
  Text said(String name) => name == 'Chats'
      ? const Text.rich(TextSpan(text: 'Chats', semanticsLabel: 'Chats, 2 new'))
      : Text(name);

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
              BrutalDestination(icon: const SizedBox(), label: said(name)),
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
                BrutalDestination(icon: const SizedBox(), label: said(name)),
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
            name: tester
                .getRect(
                  find.textContaining(RegExp('^$name', caseSensitive: false)),
                )
                .height,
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
