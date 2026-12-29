// A theme's edge is a line round a piece of clay. What has no clay at rest, a row
// of a list or a plain icon, has no line either; it comes with the clay under a
// pointer. Every row and every plain icon stood in a ring.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const line = Color(0xFFFF0000);

  /// What [child] paints, 260 by 90, at rest or under the mouse.
  Future<Uint8List> pixels(
    WidgetTester tester,
    Widget child, {
    bool hovered = false,
  }) async {
    final theme = ClayThemeData.clay(Brightness.light)
        .copyWith(edge: const BorderSide(color: line, width: 2));
    final key = GlobalKey();
    await tester.pumpWidget(
      ClayApp(
        key: UniqueKey(),
        theme: theme,
        darkTheme: theme,
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: 260,
              height: 90,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
    if (hovered) {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(find.byKey(key)));
    }
    await tester.pumpAndSettle();
    return (await tester.runAsync(() async {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage();
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!.buffer.asUint8List();
      image.dispose();
      return bytes;
    }))!;
  }

  /// How many points of [child] have the line's colour.
  Future<int> points(
    WidgetTester tester,
    Widget child, {
    bool hovered = false,
  }) async {
    final bytes = await pixels(tester, child, hovered: hovered);
    var found = 0;
    for (var i = 0; i < bytes.length; i += 4) {
      if (bytes[i] > 200 && bytes[i + 1] < 90 && bytes[i + 2] < 90) found++;
    }
    return found;
  }

  /// How often the line stands on the way through the middle of [child].
  Future<int> crossings(WidgetTester tester, Widget child) async {
    final bytes = await pixels(tester, child);
    var found = 0;
    var inside = false;
    for (var x = 0; x < 260; x++) {
      final i = (45 * 260 + x) * 4;
      final red = bytes[i] > 180 && bytes[i + 1] < 110 && bytes[i + 2] < 110;
      if (red && !inside) found++;
      inside = red;
    }
    return found;
  }

  final row = ClayListTile(title: const Text('Order paper'), onTap: () {});
  final plain = ClayIconButton.plain(
    icon: const SizedBox.square(dimension: 20),
    tooltip: 'Add',
    onPressed: () {},
  );

  testWidgets('no line where there is no clay', (tester) async {
    expect(await points(tester, row), 0);
    expect(await points(tester, plain), 0);
  });

  testWidgets('a line round what is clay', (tester) async {
    expect(
      await points(
        tester,
        ClayButton(onPressed: () {}, child: const Text('Save')),
      ),
      greaterThan(200),
    );
    expect(await points(tester, row, hovered: true), greaterThan(200));
  });

  testWidgets('an empty box and an empty ring have one line', (tester) async {
    expect(
      await crossings(
        tester,
        ClayCheckbox(value: false, onChanged: (_) {}, semanticLabel: 'Done'),
      ),
      2,
    );
    expect(
      await crossings(
        tester,
        ClayRadio<int>(
          value: 1,
          groupValue: 0,
          onChanged: (_) {},
          semanticLabel: 'Morning',
        ),
      ),
      2,
    );
  });
}
