// What floats over the page shows where it ends: by its shadow, or in a theme
// without shadows by a line.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/input/field_core.dart'
    show Fluent2PopoverSurface;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

double _apart(Color a, Color b) =>
    math.max((a.r - b.r).abs(), math.max((a.g - b.g).abs(), (a.b - b.b).abs()));

/// The colours at the left edge of [part], half way down, on a page of its own
/// ground: of the page, of the part's outermost pixel and of its inside.
Future<(Color, Color, Color)> _edge(
  WidgetTester tester,
  Fluent2ThemeData theme,
  Widget part,
) async {
  final shot = GlobalKey(), spot = GlobalKey();
  await tester.pumpWidget(
    Fluent2App(
      debugShowCheckedModeBanner: false,
      light: theme,
      dark: theme,
      brightness: theme.brightness,
      home: RepaintBoundary(
        key: shot,
        child: ColoredBox(
          color: theme.colors.neutralBackground1,
          child: Center(
            child: KeyedSubtree(key: spot, child: part),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final box = spot.currentContext!.findRenderObject()! as RenderBox;
  final page =
      shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final at = box.localToGlobal(Offset(0, box.size.height / 2), ancestor: page);
  late final ByteData bytes;
  late final int width;
  await tester.runAsync(() async {
    final image = await page.toImage(pixelRatio: 4);
    bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    width = image.width;
    image.dispose();
  });
  Color pixel(double dx) {
    final i = ((at.dy * 4).floor() * width + ((at.dx + dx) * 4).floor()) * 4;
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }

  return (pixel(-2), pixel(.5), pixel(2.5));
}

void main() {
  final floats = <String, Widget>{
    'a list or a calendar': const Fluent2PopoverSurface(
      child: SizedBox(width: 120, height: 60),
    ),
    'a menu': Fluent2Menu<int>(
      items: const [Fluent2MenuItem(1, 'Copy'), Fluent2MenuItem(2, 'Move')],
      onSelected: (_) {},
    ),
    'a popover': const Fluent2Flyout(child: SizedBox(width: 120, height: 60)),
    'a tooltip': const Fluent2TooltipBubble(message: 'Bookmark this page'),
    'a toast': const Fluent2Toast(Text('Saved')),
  };

  for (final MapEntry(key: name, value: part) in floats.entries) {
    for (final brightness in Brightness.values) {
      final theme = Fluent2ThemeData.lapis(brightness);
      testWidgets('without shadows $name has a line, ${brightness.name}', (
        tester,
      ) async {
        final (page, edge, ground) = await _edge(
          tester,
          theme.copyWith(shadows: Fluent2Shadows.flat),
          part,
        );
        expect(_apart(edge, page), greaterThan(.1), reason: 'the page');
        expect(_apart(edge, ground), greaterThan(.1), reason: 'its ground');
      });
    }

    testWidgets('over its shadow $name has none in light mode', (tester) async {
      final (_, edge, ground) = await _edge(
        tester,
        Fluent2ThemeData.lapis(Brightness.light),
        part,
      );
      expect(edge, ground);
    });
  }
}
