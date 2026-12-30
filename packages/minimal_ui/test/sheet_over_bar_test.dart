// On a phone a sheet and an action sheet cover the navigation bar. A sheet's card
// stands as far above the screen's bottom as from its sides, an action sheet's,
// whose rows run to its edge, above the home bar; both above a system's own
// buttons.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  MinimalNavItem(SizedBox.square(dimension: 20), 'Books'),
  MinimalNavItem(SizedBox.square(dimension: 20), 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => MinimalApp(home: home),
    overBar: (body) => MinimalAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: MinimalScaffold(scroll: false, body: body),
    ),
    open: (context, builder) => showMinimalBottomSheet<void>(
      context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showMinimalActionSheet(
      context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          MinimalActionSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );

  for (final (system, gap, under) in [
    (0.0, 18.0, 18.0),
    (34.0, 18.0, 34.0),
    (48.0, 48.0, 48.0),
  ]) {
    testWidgets(
      'the card stands ${gap.round()} above the bottom where the system '
      'keeps ${system.round()}',
      (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(390, 844)
          ..padding = FakeViewPadding(bottom: system)
          ..viewPadding = FakeViewPadding(bottom: system);
        addTearDown(tester.view.reset);
        late BuildContext page;
        await tester.pumpWidget(
          MinimalApp(
            home: Builder(
              builder: (context) {
                page = context;
                return const SizedBox.expand();
              },
            ),
          ),
        );
        showMinimalBottomSheet<void>(
          page,
          title: const Text('New task'),
          builder: (_) => const Text('A note'),
        ).ignore();
        await tester.pumpAndSettle();
        final card = tester.getRect(find.byType(MinimalBottomSheet));
        expect(card.bottom, moreOrLessEquals(844 - gap));
        Navigator.of(page).pop();
        await tester.pumpAndSettle();
        showMinimalActionSheet(
          page,
          actions: [
            MinimalActionSheetAction(const Text('Copy'), onPressed: () {}),
          ],
        ).ignore();
        await tester.pumpAndSettle();
        final actions = tester.getRect(find.byType(MinimalActionSheet));
        expect(actions.bottom, moreOrLessEquals(844 - under));
      },
    );
  }
}
