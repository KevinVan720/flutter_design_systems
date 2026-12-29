// A sheet covers a phone's window list and status line: its ground runs down to
// the screen's bottom, its frame stands 16 above it, and above a system's own
// buttons. The y/N question at the bottom is still an alert to a screen reader.
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/sheet.dart';

import 'faces.dart';
import 'support/plain_page.dart';

Widget _app() => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  debugShowCheckedModeBanner: false,
  builder: (context, child) =>
      TermHost(brightness: Brightness.dark, child: child!),
  home: TermScaffold(
    title: const Text('shelf'),
    destinations: const [
      TermNavigationDestination(label: Text('books')),
      TermNavigationDestination(label: Text('add')),
      TermNavigationDestination(label: Text('settings')),
    ],
    selectedIndex: 0,
    onDestinationSelected: (_) {},
    body: Builder(
      builder: (context) => Column(
        children: [
          TermButton(
            label: const Text('share'),
            onPressed: () => showTermSheet<void>(
              context: context,
              builder: (context) => TermSheet(
                title: const Text('share middlemarch'),
                actions: [
                  TermButton.filled(
                    label: const Text('copy'),
                    onPressed: () {},
                  ),
                ],
                child: const Text('a link to the book'),
              ),
            ),
          ),
          TermButton(
            label: const Text('delete'),
            onPressed: () => showTermConfirmDialog(
              context: context,
              title: const Text('delete book'),
              message: const Text('it leaves your shelf'),
              confirmLabel: 'delete',
              sheet: true,
            ),
          ),
        ],
      ),
    ),
  ),
);

void _phone(WidgetTester tester, {double inset = 0}) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(bottom: inset);
  tester.view.viewPadding = FakeViewPadding(bottom: inset);
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(loadFaces);

  testSheetOverBar(
    app: (home) => TermApp(home: home),
    overBar: (body) => TermScaffold(
      destinations: const [
        TermNavigationDestination(label: Text('books')),
        TermNavigationDestination(label: Text('settings')),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    open: (context, builder) => showTermSheet<void>(
      context: context,
      builder: (context) => TermSheet(
        title: const Text('new task'),
        child: Builder(builder: builder),
      ),
    ),
    openActions: (context, rows) => showTermActionSheet<String>(
      context: context,
      title: const Text('move to'),
      actions: [
        for (final row in rows) TermSheetAction(label: Text(row), value: row),
      ],
    ),
  );

  for (final (inset, gap) in [(0.0, 16.0), (34.0, 16.0), (48.0, 48.0)]) {
    testWidgets('a sheet at 390 covers the window list (bottom inset '
        '${inset.round()})', (tester) async {
      _phone(tester, inset: inset);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('share'));
      await tester.pumpAndSettle();
      final sheet = tester.getRect(find.byType(TermSheet));
      final ground = tester.getRect(
        find
            .ancestor(
              of: find.byType(TermSheet),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(ground.bottom, 844);
      expect(ground.width, 390);
      expect(sheet.bottom, moreOrLessEquals(844 - gap));
      // A tap over the sheet closes it.
      await tester.tapAt(Offset(195, ground.top / 2));
      await tester.pumpAndSettle();
      expect(find.byType(TermSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'the y/N question at the bottom is an alert, over the window list',
    (tester) async {
      _phone(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('delete'));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics && w.properties.role == SemanticsRole.alertDialog,
        ),
        findsOneWidget,
      );
      final question = tester.getRect(find.byType(TermConfirmDialog));
      expect(question.bottom, moreOrLessEquals(844 - 16));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(TermConfirmDialog), findsNothing);
      semantics.dispose();
    },
  );
}
