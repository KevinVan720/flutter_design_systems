// How One UI's parts move under a finger, a mouse and the keyboard.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'support.dart';

/// What a switch, a row of segments or a slider was set to.
class _Kept<T> extends StatefulWidget {
  const _Kept(this.first, this.build);
  final T first;
  final Widget Function(T value, ValueChanged<T> set) build;
  @override
  State<_Kept<T>> createState() => _KeptState<T>();
}

class _KeptState<T> extends State<_Kept<T>> {
  late T value = widget.first;
  @override
  Widget build(BuildContext context) =>
      widget.build(value, (next) => setState(() => value = next));
}

T _value<T>(WidgetTester tester) =>
    tester.state<_KeptState<T>>(find.byType(_Kept<T>)).value;

Widget _rows(int count) => CustomScrollView(
  slivers: [
    const OneSliverAppBar(title: Text('Tasks'), largeTitle: Text('All tasks')),
    SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: OneSliverListGroup(
        itemCount: count,
        itemBuilder: (context, i) =>
            OneListTile(key: ValueKey(i), title: Text('Row $i')),
      ),
    ),
  ],
);

Future<void> _app(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(402, 874),
  OneThemeData? theme,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    OneApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? OneThemeData.light(),
      brightness: Brightness.light,
      home: home,
    ),
  );
  await wait(tester);
}

void main() {
  testWidgets('a switch follows the finger and stays where it is let go', (
    tester,
  ) async {
    await show(
      tester,
      _Kept<bool>(false, (on, set) => OneSwitch(value: on, onChanged: set)),
    );
    final box = tester.getRect(find.byType(OneSwitch));
    await tester.dragFrom(
      box.centerLeft + const Offset(10, 0),
      const Offset(30, 0),
    );
    await wait(tester);
    expect(_value<bool>(tester), isTrue);
    await tester.tap(find.byType(OneSwitch));
    await wait(tester);
    expect(_value<bool>(tester), isFalse);
    await clear(tester);
  });

  testWidgets('a finger carries the pill of segments', (tester) async {
    await show(
      tester,
      _Kept<int>(
        0,
        (at, set) => OneSegmentedButton<int>(
          semanticLabel: 'Range',
          segments: const [
            OneSegment(value: 0, label: 'Day'),
            OneSegment(value: 1, label: 'Week'),
            OneSegment(value: 2, label: 'Month'),
          ],
          value: at,
          onChanged: set,
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Day')),
    );
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(
        Offset(
          (tester.getCenter(find.text('Month')).dx -
                  tester.getCenter(find.text('Day')).dx) /
              10,
          0,
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await wait(tester, 3);
    expect(_value<int>(tester), 0, reason: 'not before it is let go');
    await finger.up();
    await wait(tester);
    expect(_value<int>(tester), 2);
    await tester.tap(find.text('Week'));
    await wait(tester);
    expect(_value<int>(tester), 1);
    await clear(tester);
  });

  testWidgets('a slider follows the finger and the arrow keys', (tester) async {
    await show(
      tester,
      _Kept<double>(
        0.5,
        (at, set) => OneSlider(
          value: at,
          onChanged: set,
          autofocus: true,
          semanticLabel: 'Volume',
        ),
      ),
    );
    final box = tester.getRect(find.byType(OneSlider));
    await tester.tapAt(box.centerLeft + Offset(box.width * 0.8, 0));
    await wait(tester);
    expect(_value<double>(tester), closeTo(0.8, 0.06));
    final before = _value<double>(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await wait(tester);
    expect(_value<double>(tester), lessThan(before));
    await clear(tester);
  });

  testWidgets('the large title gets small as the page goes up', (tester) async {
    await _app(tester, _rows(40));
    double shown(String words) => tester
        .widgetList<Opacity>(
          find.ancestor(of: find.text(words), matching: find.byType(Opacity)),
        )
        .fold(1.0, (least, o) => o.opacity < least ? o.opacity : least);
    expect(shown('All tasks'), 1);
    expect(shown('Tasks'), 0);
    await tester.drag(find.text('Row 5'), const Offset(0, -200));
    await wait(tester);
    expect(shown('Tasks'), 1);
    expect(tester.getTopLeft(find.text('Tasks')).dy, lessThan(56));
    await tester.fling(find.text('Row 8'), const Offset(0, 600), 2000);
    await wait(tester, 20);
    expect(shown('All tasks'), 1);
    await clear(tester);
  });

  testWidgets('the end of a list gives way, less and less, and comes back', (
    tester,
  ) async {
    await _app(tester, _rows(40));
    final page = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Row 3')),
    );
    await finger.moveBy(const Offset(0, 40));
    var last = page.pixels;
    final steps = <double>[];
    for (var i = 0; i < 5; i++) {
      await finger.moveBy(const Offset(0, 60));
      await tester.pump();
      steps.add(last - page.pixels);
      last = page.pixels;
    }
    expect(page.pixels, lessThan(-100));
    for (var i = 1; i < steps.length; i++) {
      expect(steps[i], lessThan(steps[i - 1]));
    }
    await finger.up();
    await wait(tester);
    expect(page.pixels, closeTo(0, 0.5));
    await clear(tester);
  });

  testWidgets('a page follows the finger back, and stays when it is let go '
      'early', (tester) async {
    await _app(
      tester,
      Builder(
        builder: (context) => Center(
          child: OneButton(
            onPressed: () => Navigator.push(
              context,
              OnePageRoute<void>(builder: (_) => _rows(5)),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await wait(tester);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    Future<void> pull(double by) async {
      final finger = await tester.startGesture(const Offset(5, 500));
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(Offset(by / 10, 0));
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(
        tester.getTopLeft(find.byType(CustomScrollView)).dx,
        closeTo(by, by * 0.25),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await finger.up();
      await wait(tester);
    }

    await pull(120);
    expect(find.text('Row 1'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(CustomScrollView)).dx, 0);
    await pull(260);
    expect(find.text('Row 1'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
    await clear(tester);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('a dialog stands at a phone\'s foot and in the middle of a wide '
      'window', (tester) async {
    Widget home() => Builder(
      builder: (context) => Center(
        child: OneButton(
          onPressed: () => showOneDialog<bool>(
            context: context,
            builder: (context) => OneDialog(
              title: const Text('Delete it?'),
              actions: [
                OneButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                OneButton.primary(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await _app(tester, home());
    await tester.tap(find.text('Open'));
    await wait(tester);
    var box = tester.getRect(find.byType(OneDialog));
    expect(box.bottom, greaterThan(800));
    expect(box.width, greaterThan(340));
    final both = [
      for (final words in ['Cancel', 'Delete'])
        tester.getSize(
          find.ancestor(of: find.text(words), matching: find.byType(OneButton)),
        ),
    ];
    expect(both.first.width, both.last.width);
    await tester.tapAt(const Offset(200, 60));
    await wait(tester);
    expect(find.byType(OneDialog), findsNothing);
    await _app(tester, home(), size: const Size(1440, 900));
    await tester.tap(find.text('Open'));
    await wait(tester);
    box = tester.getRect(find.byType(OneDialog));
    expect(box.center.dy, closeTo(450, 30));
    await clear(tester);
  });

  testWidgets('a sheet goes down with the finger', (tester) async {
    await _app(
      tester,
      Builder(
        builder: (context) => Center(
          child: OneButton(
            onPressed: () => showOneBottomSheet<void>(
              context: context,
              title: const Text('Sort'),
              builder: (_) => const SizedBox(height: 300, child: Text('By')),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await wait(tester);
    expect(find.text('Sort'), findsOneWidget);
    await tester.timedDrag(
      find.text('Sort'),
      const Offset(0, 260),
      const Duration(milliseconds: 300),
    );
    await wait(tester);
    expect(find.text('Sort'), findsNothing);
    await clear(tester);
  });

  group('an app\'s places', () {
    Widget app({OneBarPlace? bar}) => _Kept<int>(
      0,
      (at, set) => OneScaffold(
        bar: bar,
        destinations: const [
          OneDestination(icon: OneIcon(OneIcons.home), label: 'Today'),
          OneDestination(icon: OneIcon(OneIcons.checklist), label: 'Tasks'),
          OneDestination(icon: OneIcon(OneIcons.settings), label: 'More'),
        ],
        selectedIndex: at,
        onDestinationSelected: set,
        floatingAction: OneFloatingActionButton(
          icon: const OneIcon(OneIcons.add),
          semanticLabel: 'New',
          onPressed: () {},
        ),
        body: Center(
          key: const ValueKey('body'),
          child: Text('Place $at', key: const ValueKey('place')),
        ),
      ),
    );

    testWidgets('float over a phone\'s page, or stand at its foot', (
      tester,
    ) async {
      await _app(tester, app());
      expect(tester.getSize(find.byKey(const ValueKey('body'))).height, 874);
      final floating = tester.getRect(find.text('Today'));
      expect(floating.bottom, lessThan(850));
      expect(floating.left, greaterThan(20));
      await tester.tap(find.text('Tasks'));
      await wait(tester);
      expect(_value<int>(tester), 1);
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Tasks')),
      );
      for (var i = 0; i < 8; i++) {
        await finger.moveBy(const Offset(9, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await wait(tester, 3);
      await finger.up();
      await wait(tester);
      expect(_value<int>(tester), 2);
      await _app(tester, app(bar: OneBarPlace.fixed));
      expect(tester.takeException(), isNull);
      expect(find.text('Today').hitTestable(), findsOneWidget);
      await clear(tester);
    });

    testWidgets('stand at a wide window\'s side, and go to its top', (
      tester,
    ) async {
      await _app(tester, app(), size: const Size(1440, 900));
      Rect body() => tester.getRect(find.byKey(const ValueKey('body')));
      expect(body().left, 280);
      expect(find.text('Tasks').hitTestable(), findsOneWidget);
      await tester.tap(find.byType(OneIconButton).first);
      await wait(tester);
      expect(body().left, closeTo(0, 0.5));
      final top = find.text('Tasks').hitTestable();
      expect(tester.getCenter(top).dy, lessThan(80));
      await tester.tap(top);
      await wait(tester);
      expect(_value<int>(tester), 1);
      await _app(tester, app(), size: const Size(900, 700));
      expect(body().left, closeTo(0, 0.5));
      await clear(tester);
    });
  });

  testWidgets('a mouse darkens a row, and leaves it as it was', (tester) async {
    await show(
      tester,
      OneListGroup(
        children: [OneListTile(title: const Text('Row'), onTap: () {})],
      ),
    );
    final row = tester.getRect(find.byType(OneListTile));
    final place = row.centerRight - const Offset(40, 0);
    final before = colorAt(tester, await seen(tester), place);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(row.center);
    await wait(tester);
    final over = colorAt(tester, await seen(tester), place);
    expect(near(before, over, 0.004), isFalse);
    await mouse.moveTo(Offset.zero);
    await wait(tester);
    expect(near(before, colorAt(tester, await seen(tester), place)), isTrue);
    await clear(tester);
  });
}
