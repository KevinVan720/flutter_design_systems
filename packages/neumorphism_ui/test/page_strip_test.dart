// A drawer or a side sheet on a phone leaves a strip of the page, 56 wide at
// least, to press on: at every text size.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

const page = ValueKey('page');

const places = [
  NeumorphicNavItem(
    label: Text('Shared with everyone'),
    short: Text('Shared with everyone'),
    icon: SizedBox.square(dimension: 20),
  ),
  NeumorphicNavItem(
    label: Text('Notifications'),
    short: Text('Notifications'),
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
  await tester.pumpWidget(NeumorphicApp(home: Builder(builder: home)));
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
            NeumorphicNavigationDrawer(
              items: places,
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
          child: NeumorphicButton(
            child: const Text('File details'),
            onPressed: () => showNeumorphicSheet<void>(
              context,
              builder: (_, close) => NeumorphicSheet(
                title: const Text('File details'),
                onClose: close,
                child: const Text('Owner: Mara Chen\nLast edited: 14 June'),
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
