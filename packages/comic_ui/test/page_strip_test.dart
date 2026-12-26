// A drawer or a side sheet on a phone leaves a strip of the page, 56 wide at
// least, to press on: at every text size.
library;

import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const page = ValueKey('page');

const places = [
  ComicNavItem(
    label: 'Shared with everyone',
    short: 'Shared with everyone',
    icon: SizedBox.square(dimension: 20),
  ),
  ComicNavItem(
    label: 'Notifications',
    short: 'Notifications',
    icon: SizedBox.square(dimension: 20),
  ),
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
  await tester.pumpWidget(ComicApp(home: Builder(builder: home)));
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
            ComicNavigationDrawer(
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
          child: ComicButton(
            child: const Text('File details'),
            onPressed: () => showComicSheet<void>(
              context,
              builder: (_) => const ComicSheet(
                title: Text('File details'),
                child: Text('Owner: Mara Chen\nLast edited: 14 June'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(ComicButton));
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

  testWidgets('a press 55 in from the edge closes the raised drawer', (
    tester,
  ) async {
    for (final size in sizes) {
      late BuildContext at;
      await show(tester, size, (context) {
        at = context;
        return const SizedBox.expand();
      });
      final raised = showComicNavigationDrawer<int>(
        at,
        builder: (context) => const ComicNavigationDrawer(destinations: places),
      );
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      await tester.tapAt(Offset(size.$1 - 55, 400));
      await tester.pumpAndSettle();
      expect(
        find.text('Notifications'),
        findsNothing,
        reason: 'width and text size: $size',
      );
      expect(await raised, isNull);
    }
  });
}
