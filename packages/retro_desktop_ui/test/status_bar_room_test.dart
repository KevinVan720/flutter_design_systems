// A page and its bar keep clear of a phone's status bar, once.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  Widget bar() => RetroDesktopMenuBar(
    menus: [
      RawMenuEntry(
        label: 'File',
        children: [RawMenuEntry(label: 'New', onPressed: () {})],
      ),
    ],
  );

  Future<MediaQueryData> show(
    WidgetTester tester,
    Widget Function(Widget body) page,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874)
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);
    late MediaQueryData seen;
    await tester.pumpWidget(
      RetroDesktopApp(
        home: page(
          Builder(
            builder: (context) {
              seen = MediaQuery.of(context);
              return const Text('The page');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return seen;
  }

  testWidgets('a page under a menu bar', (tester) async {
    final seen = await show(
      tester,
      (body) => RetroDesktopScaffold(
        appBar: bar(),
        scroll: false,
        fullBleed: true,
        body: body,
      ),
    );
    expect(tester.getRect(find.text('File')).top, inInclusiveRange(62, 110));
    // What is in the page hears of no room left to make.
    expect(seen.padding.top, 0);
  });

  testWidgets('a page under an app bar', (tester) async {
    final seen = await show(
      tester,
      (body) => RetroDesktopScaffold(
        appBar: const RetroDesktopAppBar(title: Text('Today')),
        body: body,
      ),
    );
    expect(tester.getRect(find.text('The page')).top, greaterThan(62));
    // What is in the page hears of no room left to make.
    expect(seen.padding.top, 0);
  });

  testWidgets('a menu bar in a window stands where the window has it', (
    tester,
  ) async {
    await show(
      tester,
      (body) => RetroDesktopScaffold(
        fullBleed: true,
        scroll: false,
        body: RetroDesktopDesktop(
          tiles: [
            RetroDesktopWindowColumn(
              span: 8,
              windows: [
                RetroDesktopWindow(
                  title: const Text('Disk'),
                  child: Column(children: [bar(), body]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RetroDesktopMenuBar)).height,
      lessThan(60),
    );
  });
}
