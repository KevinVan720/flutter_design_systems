// A page and its bar keep clear of a phone's status bar, once.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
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
      TermApp(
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

  testWidgets('a screen', (tester) async {
    final seen = await show(
      tester,
      (body) => TermScreen(title: const Text('Today'), body: body),
    );
    expect(tester.getRect(find.text('Today')).top, inInclusiveRange(62, 110));
    // What is in the page hears of no room left to make.
    expect(seen.padding.top, 0);
  });

  testWidgets('a frame with a top bar', (tester) async {
    final seen = await show(
      tester,
      (body) => TermScaffold(
        topBar: const TermTopBar(title: Text('slipway')),
        body: body,
      ),
    );
    expect(tester.getRect(find.text('slipway')).top, inInclusiveRange(62, 110));
    // What is in the page hears of no room left to make.
    expect(seen.padding.top, 0);
    expect(
      tester.getRect(find.text('The page')).top,
      tester.getRect(find.byType(TermTopBar)).bottom,
    );
  });

  testWidgets('a frame with a top bar and places', (tester) async {
    final seen = await show(
      tester,
      (body) => TermScaffold(
        topBar: const TermTopBar(title: Text('slipway')),
        destinations: const [
          TermNavigationDestination(label: Text('runs')),
          TermNavigationDestination(label: Text('deploy')),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
    );
    expect(tester.getRect(find.text('slipway')).top, inInclusiveRange(62, 110));
    // What is in the page hears of no room left to make.
    expect(seen.padding.top, 0);
  });
}
