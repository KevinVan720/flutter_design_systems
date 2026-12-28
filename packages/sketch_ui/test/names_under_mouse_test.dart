// Where one picks a view or a place, a mouse lays nothing under or round a name:
// at most the name takes full ink. The chosen one stays as it is, and a press
// shows.
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

void main() {
  final parts = <String, Widget>{
    'tabs': SketchTabBar<int>(
      tabs: const [
        SketchSegment(value: 0, label: 'Projects'),
        SketchSegment(value: 1, label: 'Team'),
      ],
      value: 0,
      onChanged: (_) {},
    ),
    'segmented button': SketchSegmentedButton<int>(
      segments: const [
        SketchSegment(value: 0, label: 'Projects'),
        SketchSegment(value: 1, label: 'Team'),
      ],
      selected: const {0},
      onSelectionChanged: (_) {},
    ),
    'navigation bar': SketchNavigationBar(
      destinations: const [
        SketchDestination(
          icon: SizedBox.square(dimension: 9),
          label: 'Projects',
        ),
        SketchDestination(icon: SizedBox.square(dimension: 9), label: 'Team'),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
    'navigation rail': SketchNavigationRail(
      destinations: const [
        SketchDestination(
          icon: SizedBox.square(dimension: 9),
          label: 'Projects',
        ),
        SketchDestination(icon: SizedBox.square(dimension: 9), label: 'Team'),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
  };
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: part, value: child) in parts.entries) {
      testWidgets('$part under a mouse, ${brightness.name}', (tester) async {
        await tester.pumpWidget(
          SketchApp(
            brightness: brightness,
            debugShowCheckedModeBanner: false,
            home: Center(
              child: RepaintBoundary(key: const Key('part'), child: child),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final all = tester.getRect(find.byKey(const Key('part')));

        Future<Uint32List> drawn() async => (await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const Key('part')),
              )
              .toImage();
          final bytes = await image.toByteData();
          image.dispose();
          return bytes!.buffer.asUint32List();
        }))!;

        final rest = await drawn();
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Team')));
        await tester.pumpAndSettle();
        final under = await drawn();
        final name = tester
            .getRect(find.text('Team'))
            .shift(-all.topLeft)
            .inflate(1);
        final width = all.width.ceil();
        Rect? beside;
        for (var i = 0; i < under.length; i++) {
          if (under[i] == rest[i]) continue;
          final at = Offset(i % width + .5, i ~/ width + .5);
          if (name.contains(at)) continue;
          final pixel = at & const Size.square(1);
          beside = beside?.expandToInclude(pixel) ?? pixel;
        }
        expect(beside, isNull, reason: 'drawn beside the name at $name');

        await mouse.moveTo(tester.getCenter(find.text('Projects')));
        await tester.pumpAndSettle();
        expect(listEquals(await drawn(), rest), isTrue, reason: 'the chosen');

        await mouse.moveTo(tester.getCenter(find.text('Team')));
        await mouse.down(tester.getCenter(find.text('Team')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(listEquals(await drawn(), under), isFalse, reason: 'a press');
        await mouse.up();
        await tester.pumpAndSettle();
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}
