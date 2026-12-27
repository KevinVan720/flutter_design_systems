// How wide a page is in a wide window, and what stands in line with what.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverAlign;

import 'support.dart';

const _held = ValueKey('held');

Future<void> _page(
  WidgetTester tester,
  double width, {
  double maxWidth = hyperPageWidth,
  EdgeInsets? padding,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    HyperApp(
      home: HyperScaffold(
        destinations: const [
          HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
          HyperDestination(icon: HyperIcon(HyperIcons.settings), label: 'More'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: CustomScrollView(
          slivers: [
            HyperSliverAppBar(
              title: const Text('Today'),
              maxWidth: maxWidth,
              actions: [
                HyperIconButton.plain(
                  key: const ValueKey('add'),
                  icon: const HyperIcon(HyperIcons.add),
                  semanticLabel: 'New',
                  onPressed: () {},
                ),
              ],
            ),
            HyperSliverPage(
              maxWidth: maxWidth,
              padding: padding,
              sliver: const SliverToBoxAdapter(
                child: SizedBox(key: _held, height: 1200),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await wait(tester);
}

void main() {
  Rect held(WidgetTester tester) => tester.getRect(find.byKey(_held));

  // How far the bar's button stands inside the page's edge.
  double inside(WidgetTester tester) =>
      held(tester).right -
      tester.getCenter(find.byKey(const ValueKey('add'))).dx;

  testWidgets('a page is at most 1200 wide, in the middle beside the list', (
    tester,
  ) async {
    await _page(tester, 1440);
    expect(held(tester).left, 272 + 24);
    expect(held(tester).right, 1440 - 24);
    final edge = inside(tester);
    for (final width in [1920.0, 2560.0]) {
      await _page(tester, width);
      expect(held(tester).width, hyperPageWidth);
      expect(held(tester).center.dx, 272 + (width - 272) / 2);
      expect(inside(tester), edge, reason: 'the bar at $width');
    }
  });

  testWidgets('a page can be narrower, or as wide as the window', (
    tester,
  ) async {
    await _page(tester, 1920, maxWidth: 640);
    expect(held(tester).width, 640);
    final edge = inside(tester);
    await _page(tester, 1920, maxWidth: double.infinity);
    expect(held(tester).left, 272 + 24);
    expect(held(tester).right, 1920 - 24);
    expect(inside(tester), edge);
    await _page(tester, 1920, padding: const EdgeInsets.all(40));
    expect(held(tester).width, hyperPageWidth);
  });

  testWidgets('a button with words ends where the page does', (tester) async {
    for (final width in [402.0, 1440.0, 2560.0]) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        HyperApp(
          home: CustomScrollView(
            slivers: [
              HyperSliverAppBar(
                title: const Text('Details'),
                isLarge: false,
                maxWidth: 640,
                actions: [
                  HyperButton.primary(
                    size: HyperButtonSize.small,
                    onPressed: () {},
                    child: const Text('Save'),
                  ),
                ],
              ),
              const HyperSliverPage(
                maxWidth: 640,
                sliver: SliverToBoxAdapter(
                  child: SizedBox(key: _held, height: 100),
                ),
              ),
            ],
          ),
        ),
      );
      await wait(tester);
      final button = tester.getRect(find.byType(HyperButton));
      expect(button.right, held(tester).right, reason: '$width');
      expect(
        tester.getCenter(find.text('Details')).dx,
        closeTo(held(tester).center.dx, 0.5),
        reason: '$width',
      );
    }
  });

  testWidgets('a phone\'s page has its margins, and room at its foot', (
    tester,
  ) async {
    await _page(tester, 402);
    expect(held(tester).left, 12);
    expect(held(tester).right, 402 - 12);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await wait(tester);
    expect(
      held(tester).bottom,
      lessThan(tester.getRect(find.text('More')).top),
    );
  });

  testWidgets('a short name keeps its room beside long ones', (tester) async {
    await show(
      tester,
      width: 220,
      HyperNavigationBar(
        destinations: [
          for (final name in const [
            'Overview',
            'Time',
            'Notifications',
            'Conversations',
          ])
            HyperDestination(
              icon: const HyperIcon(HyperIcons.home),
              label: name,
            ),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
    );
    final short = tester.renderObject<RenderBox>(find.text('Time'));
    expect(short.getMaxIntrinsicWidth(double.infinity), greaterThan(10));
    expect(
      short.size.width,
      closeTo(short.getMaxIntrinsicWidth(double.infinity), 0.5),
    );
    // Of the long ones the longest gives way.
    final long = tester.renderObject<RenderBox>(find.text('Conversations'));
    expect(
      long.size.width,
      lessThan(long.getMaxIntrinsicWidth(double.infinity)),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a menu opens from the edge it is given', (tester) async {
    for (final align in [RawPopoverAlign.start, RawPopoverAlign.end]) {
      await show(
        tester,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 60),
          child: HyperMenu(
            align: align,
            entries: [HyperMenuEntry(label: 'Rename', onPressed: () {})],
            builder: (context, anchor) => SizedBox(
              width: 240,
              child: HyperButton(
                onPressed: anchor.toggle,
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      final button = tester.getRect(find.byType(HyperButton));
      await tester.tap(find.byType(HyperButton));
      await wait(tester);
      // A row's words stand 20 inside the menu's edge.
      final words = tester.getRect(find.text('Rename'));
      if (align == RawPopoverAlign.start) {
        expect(words.left, closeTo(button.left + 20, 1));
      } else {
        expect(words.right, lessThanOrEqualTo(button.right - 19));
        expect(words.left, greaterThan(button.left + 21));
      }
      await clear(tester);
    }
  });

  testWidgets('a group\'s boxes stand in line with its name', (tester) async {
    double box(Type group) => tester
        .getRect(
          find
              .descendant(
                of: find.byType(group),
                matching: find.byType(HyperSurface),
              )
              .first,
        )
        .left;
    await show(
      tester,
      HyperCheckboxGroup<String>(
        legendText: 'Send me',
        options: const ['Comments', 'Reminders'],
        labelOf: (option) => option,
        value: const {'Comments'},
        onChanged: (_) {},
      ),
    );
    expect(
      box(HyperCheckboxGroup<String>),
      closeTo(tester.getRect(find.text('Send me')).left, 0.5),
    );
    await show(
      tester,
      HyperRadioGroup<String>(
        legendText: 'Sort by',
        options: const ['Due', 'Name'],
        labelOf: (option) => option,
        groupValue: 'Due',
        onChanged: (_) {},
      ),
    );
    expect(
      box(HyperRadioGroup<String>),
      closeTo(tester.getRect(find.text('Sort by')).left, 0.5),
    );
  });

  testWidgets('the button of the list at the side says what it does', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _page(tester, 1440);
    await tester.tap(find.bySemanticsLabel('Hide the side list'));
    await wait(tester);
    expect(find.bySemanticsLabel('Hide the side list'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Show the side list'));
    await wait(tester);
    expect(find.bySemanticsLabel('Hide the side list'), findsOne);
    handle.dispose();
  });

  testWidgets('tags leave no empty line under them', (tester) async {
    double high() => tester.getSize(find.byType(HyperTagInput<String>)).height;
    Future<void> tags(List<String> values) => show(
      tester,
      width: 300,
      HyperTagInput<String>(
        labelText: 'Labels',
        values: values,
        onChanged: (_) {},
      ),
    );
    await tags(['Design']);
    final one = high();
    // The two fill the line but for less than a word.
    await tags(['Design', 'Research work']);
    expect(high(), one);
    await tags(['Design', 'Research work', 'Writing']);
    expect(high(), greaterThan(one));
  });
}
