import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Clear glass is Apple's: the same under white words, black ones and none. Over a bright picture the app dims what lies under it.
void main() {
  SceneBinding.instance;
  const size = Size(440, 120), clear = GlassKind.clear;
  double lum(List<int> c) =>
      Color.fromARGB(255, c[0], c[1], c[2]).computeLuminance();
  double ratio(double a, double b) =>
      (math.max(a, b) + .05) / (math.min(a, b) + .05);

  // Words that take up room and show nothing, so that the glass under them can be read.
  const no = '        ';
  final parts = <String, Widget Function(Color? color)>{
    'a tab bar': (color) => SizedBox(
      width: 400,
      child: GlassTabBar(
        kind: clear,
        index: 0,
        color: color,
        onChanged: (_) {},
        tabs: [
          for (final name in ['T', no, no, no]) GlassTab(label: name),
        ],
      ),
    ),
    'a strip': (color) => GlassTabBar.strip(
      kind: clear,
      index: 0,
      color: color,
      onChanged: (_) {},
      tabs: [
        for (final name in ['T', no, no]) GlassTab(label: name),
      ],
    ),
  };

  Future<Seen> show(
    WidgetTester t,
    Widget part, {
    ImageProvider? photo,
    Color page = const Color(0xFFFFFFFF),
    Brightness brightness = Brightness.dark,
    bool contrast = false,
  }) async {
    await t.pumpWidget(
      stage(
        Stack(
          alignment: Alignment.center,
          children: [
            if (photo != null)
              Positioned.fill(
                child: Image(image: photo, fit: BoxFit.cover),
              ),
            part,
          ],
        ),
        color: page,
        brightness: brightness,
        contrast: contrast,
        size: size,
      ),
    );
    if (photo != null) {
      await t.runAsync(
        () => precacheImage(photo, t.element(find.byType(Image))),
      );
    }
    await t.pumpAndSettle();
    return see(t);
  }

  for (final photo in ['meadow', 'cliffs', 'night', '']) {
    testWidgets(
      'for more contrast the chosen tab reads well on its mark on clear glass over ${photo.isEmpty ? 'a white page' : 'a photo of $photo'}',
      (t) async {
        await ready(t, size: size);
        final image = photo.isEmpty
            ? null
            : MemoryImage(File('example/assets/$photo.jpg').readAsBytesSync());
        for (final name in ['a tab bar', 'a strip']) {
          final seen = await show(
                t,
                parts[name]!(null),
                photo: image,
                contrast: true,
              ),
              // The same with the chosen name drawn clear: the mark it lies on.
              under = await show(
                t,
                parts[name]!(const Color(0x00000000)),
                photo: image,
                contrast: true,
              ),
              line = t.getRect(find.text('T').first),
              // The test's font fills a square of its size in the middle of a line 1.2 times as high.
              box = Rect.fromCenter(
                center: line.center,
                width: line.width - 2,
                height: line.height / 1.2 - 2,
              );
          var least = double.infinity;
          for (var y = box.top.ceil(); y < box.bottom.floor(); y++) {
            for (var x = box.left.ceil(); x < box.right.floor(); x++) {
              final p = Offset(x + .5, y + .5);
              least = math.min(
                least,
                ratio(lum(seen.colour(p)), lum(under.colour(p))),
              );
            }
          }
          expect(least, greaterThanOrEqualTo(4.5), reason: name);
        }
      },
    );
  }

  testWidgets('clear glass is the same whatever lies on it, light and dark', (
    t,
  ) async {
    await ready(t, size: size);
    Widget glass(Widget? child, Brightness b) => Glass(
      kind: clear,
      brightness: b,
      child: SizedBox(width: 200, height: 48, child: Center(child: child)),
    );
    const white = Color(0xFFFFFFFF);
    for (final page in const [
      white,
      Color(0xFF7FA6D8),
      Color(0xFFFFC81E),
      Color(0xFF303030),
    ]) {
      Future<List<int>> tone(Widget? child, Brightness b) async => (await show(
        t,
        glass(child, b),
        page: page,
        brightness: b,
      )).colour(const Offset(220, 60));
      final bare = await tone(null, Brightness.light);
      for (final b in Brightness.values) {
        for (final (what, child) in const [
          ('nothing', null),
          ('words', Text(no)),
          ('white words', Text(no, style: TextStyle(color: white))),
          // A symbol painted all over the glass.
          ('a symbol', CustomPaint(painter: _Dot(), size: Size(200, 48))),
        ]) {
          expect(await tone(child, b), bare, reason: '$what, ${b.name}, $page');
        }
      }
    }
  });
}

class _Dot extends CustomPainter {
  const _Dot();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    const Offset(10, 10),
    4,
    Paint()..color = const Color(0xFFFFFFFF),
  );

  @override
  bool shouldRepaint(_Dot oldDelegate) => false;
}
