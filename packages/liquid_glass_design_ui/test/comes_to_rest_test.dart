import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Once a part looks as it will at rest, it asks for no more frames: a spring that swings on below a third of a pixel costs battery and shows
// nothing.
void main() {
  SceneBinding.instance;
  const phone = Size(420, 912);

  // How long frames are asked for, in milliseconds, at 120 a second.
  Future<int> moves(WidgetTester t) async {
    var frames = 0;
    await t.pump();
    while (t.binding.hasScheduledFrame && frames < 600) {
      await t.pump(const Duration(microseconds: 8333));
      frames++;
    }
    return (frames * 8.333).round();
  }

  const icon = SizedBox.square(dimension: 24);
  final tabs = [
    for (final name in ['One', 'Two', 'Three'])
      GlassTab(label: name, icon: icon),
  ];

  // [make] shows a part with a value of its own, which [set] changes.
  Future<void Function(int value)> show(
    WidgetTester t,
    Widget Function(int value, ValueChanged<int> onChanged) make,
  ) async {
    await ready(t, size: phone);
    late StateSetter change;
    var value = 0;
    await t.pumpWidget(
      stage(
        size: phone,
        Overlay.wrap(
          child: StatefulBuilder(
            builder: (context, setState) {
              change = setState;
              return Center(
                child: make(value, (to) => setState(() => value = to)),
              );
            },
          ),
        ),
      ),
    );
    await moves(t);
    return (int to) => change(() => value = to);
  }

  testWidgets('a tab bar', (t) async {
    final set = await show(
      t,
      (value, onChanged) =>
          GlassTabBar(index: value, onChanged: onChanged, tabs: tabs),
    );
    set(2);
    expect(await moves(t), lessThan(650));
    // Under a finger its lens rises, and swings as it lands.
    await t.tap(find.text('One').first);
    expect(await moves(t), lessThan(1850));
  });

  testWidgets('a switch and a slider', (t) async {
    final set = await show(
      t,
      (value, onChanged) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassSwitch(
            value: value > 0,
            onChanged: (on) => onChanged(on ? 1 : 0),
          ),
          GlassSlider(value: value > 1 ? .8 : .3, onChanged: (_) {}),
        ],
      ),
    );
    set(1);
    expect(await moves(t), lessThan(1320));
    await t.tap(find.byType(GlassSwitch));
    expect(await moves(t), lessThan(1320));
    set(2);
    expect(await moves(t), lessThan(1850));
  });

  testWidgets('a segmented control', (t) async {
    final set = await show(
      t,
      (value, onChanged) => GlassSegmentedControl<int>(
        value: value,
        onChanged: onChanged,
        children: const {0: Text('One'), 1: Text('Two'), 2: Text('Six')},
      ),
    );
    set(2);
    expect(await moves(t), lessThan(650));
    await t.tap(find.text('One').first);
    expect(await moves(t), lessThan(1580));
  });

  testWidgets('a menu', (t) async {
    await show(
      t,
      (_, _) => GlassMenu(
        items: [
          for (final name in ['Alpha', 'Beta', 'Gamma'])
            GlassMenuItem(onSelected: () {}, label: name),
        ],
        child: const Text('Menu'),
      ),
    );
    await t.tap(find.text('Menu').first);
    expect(await moves(t), lessThan(920));
    await t.tapAt(const Offset(10, 10));
    expect(await moves(t), lessThan(1020));
  });

  testWidgets('a sheet', (t) async {
    final set = await show(
      t,
      (value, onChanged) => GlassSheet(
        open: value > 0,
        onOpenChanged: (open) => onChanged(open ? 1 : 0),
        content: (context) => const SizedBox(height: 300),
        child: const SizedBox.expand(),
      ),
    );
    set(1);
    expect(await moves(t), lessThan(800));
    set(0);
    expect(await moves(t), lessThan(420));
  });

  testWidgets('a page', (t) async {
    await ready(t, size: phone);
    final navigator = GlobalKey<NavigatorState>();
    Route<void> page(String title) => GlassPageRoute<void>(
      builder: (context) => GlassBarRoom(
        bar: GlassNavigationBar(
          title: Text(title),
          trailing: [
            GlassButtonGroup(
              items: [
                GlassBarItem(
                  icon: icon,
                  semanticLabel: title,
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
        builder: (context, top) => const SizedBox.expand(),
      ),
    );
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: phone),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScope(
            child: Navigator(
              key: navigator,
              onGenerateRoute: (_) => page('First'),
            ),
          ),
        ),
      ),
    );
    await moves(t);
    navigator.currentState!.push(page('Second'));
    expect(await moves(t), lessThan(900));
    navigator.currentState!.pop();
    expect(await moves(t), lessThan(900));
  });
}
