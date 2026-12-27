// A page stands over a phone's keyboard: a field at its foot, and its footer,
// stay in sight, with the shell's tab bar under the page and without.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

const _window = Size(390, 844);
const _keyboard = 300.0;

void main() {
  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view
      ..physicalSize = _window
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 47, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      FrostedApp(brightness: Brightness.light, home: home),
    );
    await tester.pumpAndSettle();
  }

  Future<void> raise(WidgetTester tester) async {
    tester.view
      ..viewInsets = const FakeViewPadding(bottom: _keyboard)
      ..padding = const FakeViewPadding(top: 47);
    await tester.pumpAndSettle();
  }

  Widget shell(Widget page) => FrostedAppShell(
    destinations: const [
      FrostedNavItem(Icon(FrostedGlyphs.house), Text('Books')),
      FrostedNavItem(Icon(FrostedGlyphs.add), Text('Add')),
    ],
    branches: [(context) => page, (context) => page],
  );

  // The page's own list, and a comment field under it.
  final comments = FrostedScaffold(
    scroll: false,
    topBar: const FrostedAppBar(title: Text('Dune')),
    body: Column(
      children: [
        Expanded(
          child: ListView(
            children: [for (var i = 0; i < 40; i++) Text('Comment $i')],
          ),
        ),
        const FrostedTextField(label: Text('Comment')),
      ],
    ),
  );

  for (final (name, home) in [
    ('alone', comments),
    ('over a tab bar', shell(comments)),
  ]) {
    testWidgets('a field at the foot stands over the keyboard, $name', (
      tester,
    ) async {
      await pump(tester, home);
      final field = find.byType(FrostedTextField);
      final rest = tester.getRect(field);
      await raise(tester);
      final up = tester.getRect(field);
      const edge = 844 - _keyboard;
      expect(up.bottom, lessThanOrEqualTo(edge));
      // On it, not a tab bar's height above.
      expect(up.bottom, greaterThan(edge - 48));
      expect(up.height, rest.height);
    });
  }

  for (final (name, inShell) in [('alone', false), ('over a tab bar', true)]) {
    testWidgets('the footer stands over the keyboard, $name', (tester) async {
      final page = FrostedScaffold(
        topBar: const FrostedAppBar(title: Text('Add a book')),
        footer: FrostedButton(onPressed: () {}, child: const Text('Save')),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < 12; i++) FrostedTextField(label: Text('$i')),
          ],
        ),
      );
      await pump(tester, inShell ? shell(page) : page);
      await tester.scrollUntilVisible(
        find.byType(FrostedTextField).last,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byType(FrostedTextField).last);
      await raise(tester);
      const edge = 844 - _keyboard;
      final save = tester.getRect(find.widgetWithText(FrostedButton, 'Save'));
      expect(save.bottom, lessThanOrEqualTo(edge - 8));
      expect(save.bottom, greaterThan(edge - 48));
      // What is typed in is seen whole between the two.
      expect(
        tester.getRect(find.byType(EditableText).last).bottom,
        lessThanOrEqualTo(save.top),
      );
    });
  }

  testWidgets('what stands in the page is told of no keyboard twice', (
    tester,
  ) async {
    late MediaQueryData seen;
    await pump(
      tester,
      FrostedScaffold(
        scroll: false,
        body: Builder(
          builder: (context) {
            seen = MediaQuery.of(context);
            return const SizedBox.expand();
          },
        ),
      ),
    );
    expect(seen.padding.bottom, 34);
    await raise(tester);
    expect(seen.viewInsets.bottom, 0);
    expect(seen.padding.bottom, 0);
  });
}
