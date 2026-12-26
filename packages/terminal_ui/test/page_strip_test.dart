// A drawer or a side sheet on a phone leaves a strip of the page, 56 wide at
// least, to press on: at every text size.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

const page = ValueKey('page');

const places = [
  TermNavigationDestination(
    label: Text('Shared with everyone'),
    glyph: Text('#'),
  ),
  TermNavigationDestination(label: Text('Notifications'), glyph: Text('?')),
];

/// Every phone's width with every text size.
final sizes = [
  for (final width in [320.0, 360.0, 402.0])
    for (final text in [1.0, 1.5, 2.0]) (width, text),
];

Future<void> show(
  WidgetTester tester,
  (double, double) size,
  WidgetBuilder home,
) async {
  final (width, text) = size;
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 800);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(TermApp(home: Builder(builder: home)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the drawer leaves 56 of a phone beside it', (tester) async {
    for (final size in sizes) {
      await show(
        tester,
        size,
        (context) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TermSideBar(
              destinations: places,
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
            const Expanded(child: SizedBox.expand(key: page)),
          ],
        ),
      );
      expect(
        tester.getSize(find.byKey(page)).width,
        greaterThanOrEqualTo(56),
        reason: 'width and text size: $size',
      );
    }
  });

  testWidgets('a press 55 in from the edge closes the side sheet', (
    tester,
  ) async {
    for (final size in sizes) {
      await show(
        tester,
        size,
        (context) => Center(
          child: TermButton(
            label: const Text('File details'),
            onPressed: () => showTermSideSheet<void>(
              context: context,
              builder: (sheet) => TermSideSheet(
                title: const Text('File details'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Owner: Mara Chen\nLast edited: 14 June'),
                    const SizedBox(height: 12),
                    TermButton(
                      label: const Text('Done'),
                      onPressed: () => Navigator.pop(sheet),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('File details'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Owner'), findsOneWidget);
      await tester.tapAt(const Offset(55, 400));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Owner'),
        findsNothing,
        reason: 'width and text size: $size',
      );
    }
  });
}
