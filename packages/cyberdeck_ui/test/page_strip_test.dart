// A drawer or a side sheet on a phone leaves a strip of the page, 56 wide at
// least, to press on: at every text size.
library;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const page = ValueKey('page');

const places = [
  CyberdeckDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Shared with everyone'),
  ),
  CyberdeckDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Notifications'),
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
  await tester.pumpWidget(CyberdeckApp(home: Builder(builder: home)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the drawer leaves 56 of a phone beside it', (tester) async {
    for (final size in sizes) {
      await show(
        tester,
        size,
        (context) => CyberdeckScaffold(
          modeForWidth: (_) => RawNavigationMode.sidebar,
          destinations: places,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const SizedBox.expand(key: page),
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
          child: CyberdeckButton(
            onPressed: () => showCyberdeckSideSheet<void>(
              context: context,
              title: const Text('File details'),
              builder: (_) =>
                  const Text('Owner: Mara Chen\nLast edited: 14 June'),
            ),
            child: const Text('File details'),
          ),
        ),
      );
      await tester.tap(find.byType(CyberdeckButton));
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
