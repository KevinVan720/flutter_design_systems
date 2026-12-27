// While a page glides, what stands still over it answers at once; a row only
// stops the page.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

HyperIconButton _button(String name, List<String> pressed) => HyperIconButton(
  icon: const HyperIcon(HyperIcons.filter),
  semanticLabel: name,
  onPressed: () => pressed.add(name),
);

/// Rows under a title with a button and a field to search with.
class _Page extends StatelessWidget {
  const _Page(this.pressed, {this.search, this.ignoring = false});

  final List<String> pressed;
  final FocusNode? search;
  final bool ignoring;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverIgnorePointer(
        ignoring: ignoring,
        sliver: HyperSliverAppBar(
          title: const Text('Tasks'),
          largeTitle: const Text('All tasks'),
          searchField: HyperSearchField(focusNode: search),
          actions: [_button('filter', pressed)],
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        sliver: HyperSliverListGroup(
          itemCount: 200,
          itemBuilder: (context, i) => HyperListTile(
            key: ValueKey(i),
            title: Text('Row $i'),
            onTap: () => pressed.add('row'),
          ),
        ),
      ),
    ],
  );
}

Future<void> _show(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(402, 874),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    HyperApp(
      debugShowCheckedModeBanner: false,
      theme: HyperThemeData.light(),
      brightness: Brightness.light,
      home: home,
    ),
  );
  await wait(tester);
}

/// Throws what scrolls at [at] [by] dp, and leaves it gliding.
Future<ScrollPosition> _throw(
  WidgetTester tester,
  Offset at,
  ScrollPosition position, {
  double by = -300,
}) async {
  await tester.flingFrom(at, Offset(0, by), 3000);
  await tester.pump(const Duration(milliseconds: 60));
  final before = position.pixels;
  await tester.pump(const Duration(milliseconds: 16));
  expect(position.pixels, isNot(before), reason: 'it glides');
  return position;
}

ScrollPosition _page(WidgetTester tester) =>
    Scrollable.of(tester.element(find.byType(HyperListTile).first)).position;

const _middle = Offset(200, 600);

void main() {
  testWidgets('a button in the title bar answers while the page glides', (
    tester,
  ) async {
    final pressed = <String>[];
    await _show(tester, _Page(pressed));
    final button = find.byType(HyperIconButton).first;
    await _throw(tester, _middle, _page(tester));
    await tester.tap(button, warnIfMissed: false);
    expect(pressed, ['filter']);
    await wait(tester);
    await tester.tap(button);
    expect(pressed, ['filter', 'filter'], reason: 'at rest it is pressed once');
    await clear(tester);
  });

  testWidgets('the field to search with takes the caret while the page still '
      'swings', (tester) async {
    final search = FocusNode();
    addTearDown(search.dispose);
    await _show(tester, _Page([], search: search));
    final page = _page(tester)..jumpTo(200);
    await tester.pump();
    await _throw(tester, _middle, page, by: 300);
    for (var i = 0; i < 60 && page.pixels > 0; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 16));
    expect(page.pixels, isNot(0), reason: 'it swings');
    await tester.tap(find.byType(HyperSearchField), warnIfMissed: false);
    await tester.pump();
    expect(search.hasFocus, isTrue);
    await clear(tester);
  });

  testWidgets('a tap on a row stops the page and does no more', (tester) async {
    final pressed = <String>[];
    await _show(tester, _Page(pressed));
    final page = await _throw(tester, _middle, _page(tester));
    await tester.tapAt(_middle);
    await tester.pump();
    final at = page.pixels;
    await wait(tester);
    expect(page.pixels, at);
    expect(pressed, isEmpty);
    await tester.tapAt(_middle);
    expect(pressed, ['row']);
    await clear(tester);
  });

  testWidgets('a drag that begins on the bar still moves the page', (
    tester,
  ) async {
    await _show(tester, const _Page([]));
    final page = await _throw(tester, _middle, _page(tester));
    final finger = await tester.startGesture(const Offset(200, 30));
    await tester.pump();
    final before = page.pixels;
    await finger.moveBy(const Offset(0, -60));
    await finger.moveBy(const Offset(0, -60));
    await tester.pump();
    expect(page.pixels, greaterThan(before + 60));
    await finger.up();
    await clear(tester);
  });

  testWidgets('a bar the app keeps presses from gets none', (tester) async {
    final pressed = <String>[];
    await _show(tester, _Page(pressed, ignoring: true));
    await _throw(tester, _middle, _page(tester));
    await tester.tap(find.byType(HyperIconButton).first, warnIfMissed: false);
    expect(pressed, isEmpty);
    await clear(tester);
  });

  testWidgets('the buttons over a sheet that glides answer', (tester) async {
    final pressed = <String>[];
    await _show(
      tester,
      Builder(
        builder: (context) => Center(
          child: HyperButton(
            onPressed: () => showHyperBottomSheet<void>(
              context: context,
              title: const Text('Filter'),
              trailing: _button('done', pressed),
              builder: (context) => Column(
                children: [
                  for (var i = 0; i < 80; i++)
                    HyperListTile(title: Text('Row $i')),
                ],
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await wait(tester);
    await _throw(tester, _middle, _page(tester));
    await tester.tap(find.byType(HyperIconButton).last, warnIfMissed: false);
    expect(pressed, ['done']);
    await clear(tester);
  });

  testWidgets('the buttons over a list at the side that glides answer', (
    tester,
  ) async {
    final pressed = <String>[];
    await _show(
      tester,
      size: const Size(1280, 800),
      HyperScaffold(
        destinations: const [
          HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
          HyperDestination(icon: HyperIcon(HyperIcons.user), label: 'More'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        sideActions: [_button('new', pressed)],
        sideChildren: [
          for (var i = 0; i < 80; i++) HyperListTile(title: Text('Row $i')),
        ],
        body: const SizedBox(),
      ),
    );
    await _throw(tester, tester.getCenter(find.text('Row 5')), _page(tester));
    await tester.tap(find.bySemanticsLabel('new'), warnIfMissed: false);
    expect(pressed, ['new']);
    await clear(tester);
  });
}
