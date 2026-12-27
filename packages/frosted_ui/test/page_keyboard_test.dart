// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const double _keyboard = 328;
final _field = FrostedTextField(labelText: 'Comment', onChanged: (_) {});

Widget _harbour(BuildContext context) =>
    const ColoredBox(color: Color(0xff336699));

Widget _overTabBar(Widget body) {
  Widget page(BuildContext context) =>
      FrostedScaffold(scroll: false, body: body);
  return FrostedAppShell(
    destinations: const [
      FrostedNavItem(Icon(FrostedGlyphs.house), Text('Books')),
      FrostedNavItem(Icon(FrostedGlyphs.add), Text('Add')),
    ],
    branches: [page, (context) => const SizedBox()],
  );
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(402, 874)
    ..padding = const FakeViewPadding(top: 62, bottom: 34)
    ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(FrostedApp(home: home));
  await tester.pumpAndSettle();
}

Future<void> _raise(WidgetTester tester) async {
  tester.view
    ..viewInsets = const FakeViewPadding(bottom: _keyboard)
    ..padding = const FakeViewPadding(top: 62);
  await tester.pumpAndSettle();
}

void main() {
  testPageKeyboard(
    app: (home) => FrostedApp(home: home),
    page: (body) => FrostedScaffold(scroll: false, body: body),
    overTabBar: _overTabBar,
    field: _field,
    footerPage: (body, footer) => FrostedScaffold(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => FrostedApp(home: home),
    open: (context, builder) => showFrostedBottomSheet<void>(
      context,
      builder: (context) => FrostedBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    field: _field,
  );

  testWidgets('what stands in the page is told of no keyboard twice', (
    tester,
  ) async {
    late MediaQueryData seen;
    await _pump(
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
    await _raise(tester);
    expect(seen.viewInsets.bottom, 0);
    expect(seen.padding.bottom, 0);
  });

  for (final (name, page) in [
    ('alone', (Widget body) => FrostedScaffold(scroll: false, body: body)),
    ('over a tab bar', _overTabBar),
  ]) {
    testWidgets('a board stands over the keyboard to its last card, $name', (
      tester,
    ) async {
      final cards = [for (var i = 0; i < 20; i++) 'Card $i'];
      await _pump(
        tester,
        page(
          Column(
            children: [
              Expanded(
                child: FrostedBoard<String>(
                  columns: [
                    RawBoardColumn(id: 0, label: 'To do', items: cards),
                  ],
                  labelOf: (card) => card,
                  onMove: (_) {},
                  itemBuilder: (context, card) => Text(card),
                ),
              ),
              _field,
            ],
          ),
        ),
      );
      await tester.showKeyboard(find.byType(EditableText));
      await _raise(tester);
      await tester.scrollUntilVisible(
        find.text(cards.last),
        120,
        scrollable: find
            .descendant(
              of: find.byType(FrostedBoard<String>),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Scrollable && widget.axis == Axis.vertical,
              ),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text(cards.last)).bottom,
        lessThan(tester.getRect(find.byType(FrostedTextField)).top),
      );
      expect(
        tester.getRect(find.byType(FrostedTextField)).bottom,
        lessThanOrEqualTo(874 - _keyboard),
      );
    });
  }

  testWidgets('a picture opens without the keyboard over it', (tester) async {
    await _pump(
      tester,
      FrostedScaffold(
        body: Column(
          children: [
            const SizedBox.square(
              dimension: 120,
              child: FrostedThumbnail(
                images: [
                  RawViewerImage.builder(
                    _harbour,
                    size: Size(400, 300),
                    title: 'Harbour',
                  ),
                ],
                index: 0,
              ),
            ),
            _field,
          ],
        ),
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    await _raise(tester);
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.byType(FrostedThumbnail));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
