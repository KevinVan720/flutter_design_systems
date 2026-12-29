// How One UI's parts move under a finger, a mouse and the keyboard.
import 'dart:async' show unawaited;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:one_design_ui/src/face/fading.dart';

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
  testWidgets('a button in the bar answers while the page still glides', (
    tester,
  ) async {
    var pressed = 0;
    var opened = 0;
    await _app(
      tester,
      CustomScrollView(
        slivers: [
          OneSliverAppBar(
            title: const Text('Tasks'),
            actions: [
              OneIconButton.plain(
                icon: const OneIcon(OneIcons.search),
                semanticLabel: 'Search',
                onPressed: () => pressed++,
              ),
            ],
          ),
          SliverList.builder(
            itemCount: 200,
            itemBuilder: (context, i) =>
                OneListTile(title: Text('Row $i'), onTap: () => opened++),
          ),
        ],
      ),
    );
    final page = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    Future<void> swipe() async {
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -300),
        3000,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(page.isScrollingNotifier.value, isTrue);
    }

    await swipe();
    await tester.tap(find.byType(OneIconButton), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 50));
    expect(pressed, 1);
    await wait(tester);
    final at = page.pixels;
    await tester.pump(const Duration(milliseconds: 200));
    expect(page.pixels, at, reason: 'the tap stops the page too');
    // At rest a tap counts once.
    await tester.tap(find.byType(OneIconButton));
    await wait(tester);
    expect(pressed, 2);
    // A tap on a row only stops the page.
    await swipe();
    await tester.tapAt(const Offset(200, 500));
    await wait(tester);
    expect(opened, 0);
    await clear(tester);
  });

  testWidgets('a switch keeps its size in a wider place', (tester) async {
    Size track() => tester.getSize(
      find
          .descendant(
            of: find.byType(OneSwitch),
            matching: find.byType(GestureDetector),
          )
          .last,
    );
    for (final width in [null, 36.0, 300.0]) {
      await _app(
        tester,
        Center(
          child: SizedBox(
            width: width,
            child: OneSwitch(
              value: true,
              semanticLabel: 'Mail',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(track(), const Size(32, 20), reason: '$width');
    }
  });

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

  testWidgets('a press on what stands in a row is not the row\'s', (
    tester,
  ) async {
    var opened = 0;
    await show(
      tester,
      OneListGroup(
        children: [
          _Kept<bool>(
            true,
            (on, set) => OneListTile(
              title: const Text('Reminder'),
              split: true,
              trailing: OneSwitch(value: on, onChanged: set),
              onTap: () => opened++,
            ),
          ),
        ],
      ),
    );
    final row = tester.getRect(find.byType(OneListTile));
    Future<Color> ground() async =>
        colorAt(tester, await seen(tester), row.center);
    final rest = await ground();
    Future<Color> held(Offset place) async {
      final finger = await tester.startGesture(place);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final color = await ground();
      await finger.up();
      await wait(tester);
      return color;
    }

    expect(await held(tester.getCenter(find.byType(OneSwitch))), rest);
    expect(_value<bool>(tester), isFalse);
    expect(opened, 0);
    expect(near(await held(row.center), rest, 0.01), isFalse);
    expect(opened, 1);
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

  testWidgets('a page that opens where it was left shows no name on its list', (
    tester,
  ) async {
    final left = ScrollController(initialScrollOffset: 200);
    addTearDown(left.dispose);
    await _app(
      tester,
      CustomScrollView(
        controller: left,
        slivers: [
          const OneSliverAppBar(title: Text('Tasks'), isLarge: false),
          SliverList.builder(
            itemCount: 60,
            itemBuilder: (context, i) => OneListTile(title: Text('Row $i')),
          ),
        ],
      ),
    );
    double shown() => tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text('Tasks'), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    expect(shown(), 0);

    left.jumpTo(0);
    await wait(tester);
    expect(shown(), 1);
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
    // The page stays where it is, and what is on it gets a little taller.
    final row = find.text('Row 5');
    final rest = tester.getCenter(row).dy;
    await finger.moveBy(const Offset(0, 40));
    await tester.pump();
    var last = tester.getCenter(row).dy;
    final steps = <double>[];
    for (var i = 0; i < 5; i++) {
      await finger.moveBy(const Offset(0, 60));
      await tester.pump();
      steps.add(tester.getCenter(row).dy - last);
      last = tester.getCenter(row).dy;
    }
    expect(page.pixels, 0);
    expect(last, greaterThan(rest + 10));
    for (var i = 1; i < steps.length; i++) {
      expect(steps[i], lessThan(steps[i - 1]));
    }
    await finger.up();
    await wait(tester);
    expect(tester.getCenter(row).dy, closeTo(rest, 0.5));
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
      final page = find.byType(CustomScrollView);
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        // An iPhone's page goes with the finger, from where it is clear that it
        // pulls, and keeps its size.
        expect(
          tester.getTopLeft(page).dx,
          inInclusiveRange(by - 2 * kTouchSlop, by),
        );
        expect(tester.getRect(page).width, 402);
      } else {
        // It gets smaller under the finger, a little to its side.
        expect(tester.getTopLeft(page).dx, greaterThan(by * 0.2));
        expect(tester.getRect(page).width, lessThan(402 * 0.98));
      }
      await tester.pump(const Duration(milliseconds: 300));
      await finger.up();
      await wait(tester);
    }

    await pull(70);
    expect(find.text('Row 1'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(CustomScrollView)).dx, 0);
    await pull(260);
    expect(find.text('Row 1'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
    await clear(tester);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('a dialog stands at a phone\'s foot, and in a wide window under '
      'what opened it', (tester) async {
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
    final opened = tester.getRect(find.byType(OneButton).first);
    expect(box.top, closeTo(opened.bottom + 10, 8));
    expect(box.center.dx, closeTo(opened.center.dx, 1));
    await clear(tester);
  });

  testWidgets('a dialog is gone before the page behind it is light again', (
    tester,
  ) async {
    await _app(
      tester,
      Builder(
        builder: (context) => Center(
          child: OneButton(
            onPressed: () => showOneDialog<void>(
              context: context,
              builder: (context) => const OneDialog(title: Text('Saved')),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    Future<double> light() async =>
        colorAt(tester, await seen(tester), const Offset(20, 200)).r;
    final before = await light();
    await tester.tap(find.text('Open'));
    await wait(tester);
    final under = await light();
    expect(under, lessThan(before - 0.1));
    await tester.tapAt(const Offset(200, 60));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 145));
    // Half the way back, evenly, and nothing is left of the dialog.
    expect(await light(), closeTo((before + under) / 2, 0.03));
    final shown = tester.widget<OneFading>(
      find
          .ancestor(of: find.text('Saved'), matching: find.byType(OneFading))
          .last,
    );
    expect(shown.opacity!.value, 0);
    await wait(tester);
    expect(find.text('Saved'), findsNothing);
    expect(await light(), closeTo(before, 0.004));
    await clear(tester);
  });

  testWidgets('a touch beside an open menu closes it and does no more', (
    tester,
  ) async {
    var presses = 0;
    await _app(
      tester,
      Column(
        children: [
          const SizedBox(height: 60),
          OneMenu(
            entries: [OneMenuEntry(label: 'Rename', onPressed: () {})],
            builder: (context, anchor) =>
                OneButton(onPressed: anchor.toggle, child: const Text('More')),
          ),
          const SizedBox(height: 400),
          OneButton(onPressed: () => presses++, child: const Text('Below')),
        ],
      ),
    );
    await tester.tap(find.text('More'));
    await wait(tester);
    expect(find.text('Rename'), findsOneWidget);
    await tester.tap(find.text('Below'), warnIfMissed: false);
    await wait(tester);
    expect(find.text('Rename'), findsNothing);
    expect(presses, 0);
    await tester.tap(find.text('Below'));
    expect(presses, 1);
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

    testWidgets('lie under a sheet, which tells the page its notes', (
      tester,
    ) async {
      await _app(tester, app());
      final page = tester.element(find.text('Place 0'));
      unawaited(
        showOneBottomSheet<void>(
          context: page,
          builder: (_) => const SizedBox(height: 200, child: Text('Sort by')),
        ),
      );
      await wait(tester);
      final sheet = tester.element(find.text('Sort by'));
      expect(tester.getRect(find.byType(OneSheet)).bottom, 874 - 22);
      // What is said as it closes stays when it is gone.
      Navigator.pop(sheet);
      showOneToast(sheet, const Text('Sorted'));
      await wait(tester);
      expect(find.text('Sort by'), findsNothing);
      expect(find.text('Sorted'), findsOneWidget);
      await clear(tester);
    });

    testWidgets('blur what is behind them once with the action beside them', (
      tester,
    ) async {
      await _app(tester, app());
      final keys = <BackdropKey?>[];
      void look(Layer layer) {
        if (layer is BackdropFilterLayer) keys.add(layer.backdropKey);
        if (layer is! ContainerLayer) return;
        for (var l = layer.firstChild; l != null; l = l.nextSibling) {
          look(l);
        }
      }

      look(tester.binding.renderViews.first.debugLayer!);
      expect(keys, hasLength(2));
      expect(keys.toSet(), hasLength(1));
      expect(keys.first, isNotNull);
      await clear(tester);
    });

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
      await tester.tap(find.text('More'));
      await wait(tester);
      expect(_value<int>(tester), 2);
      await _app(tester, app(bar: OneBarPlace.fixed));
      expect(tester.takeException(), isNull);
      expect(find.text('Today').hitTestable(), findsOneWidget);
      await clear(tester);
    });

    testWidgets('stand at a wide window\'s side, with or without their names', (
      tester,
    ) async {
      await _app(tester, app(), size: const Size(1440, 900));
      Rect body() => tester.getRect(find.byKey(const ValueKey('body')));
      expect(body().left, 296);
      expect(find.text('Tasks').hitTestable(), findsOneWidget);
      await tester.tap(find.byType(OneIconButton).first);
      await wait(tester);
      expect(body().left, closeTo(76, 0.5));
      await tester.tap(
        find
            .byWidgetPredicate(
              (v) => v is OneIcon && v.icon == OneIcons.checklist,
            )
            .hitTestable(),
      );
      await wait(tester);
      expect(_value<int>(tester), 1);
      await _app(tester, app(), size: const Size(900, 700));
      expect(body().left, closeTo(76, 0.5));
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
