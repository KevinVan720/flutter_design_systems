// The chosen part of a choice keeps its face under the pointer; the others
// answer it.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

Widget _page(Brightness brightness, Widget child) => FrostedApp(
  debugShowCheckedModeBanner: false,
  builder: (context, page) => FrostedHost(brightness: brightness, child: page!),
  home: Center(child: child),
);

const _segments = [
  FrostedButtonSegment('week', Text('Week')),
  FrostedButtonSegment('month', Text('Month')),
];

const _items = [
  FrostedNavItem(SizedBox.square(dimension: 20), Text('Week')),
  FrostedNavItem(SizedBox.square(dimension: 20), Text('Month')),
];

final _controls = <String, Widget>{
  'pressables with faces': Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (i, name) in ['Week', 'Month'].indexed)
        FrostedPressable(
          onPressed: () {},
          selected: i == 0,
          child: ColoredBox(
            color: Color(i == 0 ? 0xFFFFFFFF : 0x00FFFFFF),
            child: SizedBox(
              width: 80,
              height: 36,
              child: Center(child: Text(name)),
            ),
          ),
        ),
    ],
  ),
  'segmented button': FrostedSegmentedButton(
    label: 'Range',
    segments: _segments,
    value: 'week',
    onChanged: (_) {},
  ),
  'toggle group': FrostedToggleGroup(
    semanticLabel: 'Range',
    segments: _segments,
    selected: const {'week'},
    onSelectionChanged: (_) {},
  ),
  'filter chips': FrostedFilterChipGroup(
    options: const [
      FrostedFilterOption('week', Text('Week')),
      FrostedFilterOption('month', Text('Month')),
    ],
    value: 'week',
    onChanged: (_) {},
  ),
  'navigation bar': FrostedNavigationBar(
    items: _items,
    onDestinationSelected: (_) {},
  ),
  'navigation rail': SizedBox(
    height: 400,
    child: FrostedNavigationRail(
      items: _items,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
  ),
  'navigation drawer': SizedBox(
    width: 260,
    height: 400,
    child: FrostedNavigationDrawer(
      items: _items,
      onDestinationSelected: (_) {},
    ),
  ),
};

void main() {
  for (final MapEntry(key: name, value: control) in _controls.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('$name: the chosen part keeps its face, '
          '${brightness.name}', (tester) async {
        await tester.pumpWidget(
          _page(
            brightness,
            RepaintBoundary(key: const Key('control'), child: control),
          ),
        );
        await tester.pumpAndSettle();

        Future<Uint8List> drawn() async => (await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const Key('control')),
              )
              .toImage();
          final bytes = await image.toByteData();
          image.dispose();
          return bytes!.buffer.asUint8List();
        }))!;

        final rest = await drawn();
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Week')));
        await tester.pumpAndSettle();
        expect(listEquals(await drawn(), rest), isTrue, reason: 'the chosen');
        await mouse.moveTo(tester.getCenter(find.text('Month')));
        await tester.pumpAndSettle();
        expect(listEquals(await drawn(), rest), isFalse, reason: 'another');
      });
    }
  }
}
