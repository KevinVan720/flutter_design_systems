// On a page without shadows (Fluent2Shadows.flat) what opens over it has a line
// round it: a field's own in light mode, the one it always has in the dark.
import 'dart:typed_data';

import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _part = Key('part');
const _size = Size(800, 600);

Widget _button(void Function(BuildContext context) open) => Builder(
  builder: (context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => open(context),
    child: const SizedBox(width: 120, height: 40),
  ),
);

final Map<String, Widget Function()> _parts = {
  "a select's list": () => Fluent2Select<int>(
    options: const [Fluent2Option(0, 'Draft'), Fluent2Option(1, 'Final')],
    value: 0,
    onChanged: (_) {},
  ),
  "a combobox's list": () => Fluent2Combobox<int>(
    options: const [Fluent2Option(0, 'Draft'), Fluent2Option(1, 'Final')],
    value: 0,
    onChanged: (_) {},
  ),
  'a menu': () => _button(
    (context) => Fluent2Menu.show(
      context,
      items: const [Fluent2MenuItem(0, 'Rename'), Fluent2MenuItem(1, 'Move')],
    ),
  ),
  'a calendar': () =>
      Fluent2DatePicker(value: DateTime(2026, 11, 20), onChanged: (_) {}),
  'a popover': () => _button(
    (context) => Fluent2Flyout.show<void>(
      context,
      preferBelow: true,
      builder: (_) => const SizedBox(width: 160, height: 60),
    ),
  ),
};

/// The colours of the leftmost column of what a press on [part] draws under
/// it, over the middle half of its height.
Future<Set<int>> _edge(
  WidgetTester tester,
  Fluent2ThemeData theme,
  Widget part,
) async {
  tester.view
    ..physicalSize = _size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final screen = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: screen,
      child: Fluent2App(
        debugShowCheckedModeBanner: false,
        light: theme,
        dark: theme,
        brightness: theme.brightness,
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(80, 20, 80, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [KeyedSubtree(key: _part, child: part)],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  Future<ByteData> shot() async => (await tester.runAsync(() async {
    final image =
        await (screen.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes;
  }))!;

  final closed = await shot();
  final foot = tester.getRect(find.byKey(_part)).bottom.ceil() + 1;
  await tester.tap(find.byKey(_part));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  final open = await shot();
  final width = _size.width.toInt(), height = _size.height.toInt();
  int at(ByteData picture, int x, int y) =>
      picture.getUint32((y * width + x) * 4);
  bool changed(int x, int y) => at(open, x, y) != at(closed, x, y);
  for (var x = 0; x < width; x++) {
    final rows = [
      for (var y = foot; y < height; y++)
        if (changed(x, y)) y,
    ];
    if (rows.isEmpty) continue;
    final high = rows.last - rows.first;
    return {
      for (var y = rows.first + high ~/ 4; y <= rows.last - high ~/ 4; y++)
        at(open, x, y),
    };
  }
  return {};
}

int _rgba(Color color) =>
    (color.toARGB32() << 8 & 0xFFFFFFFF) | color.toARGB32() >> 24;

void main() {
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: part) in _parts.entries) {
      testWidgets('$name has an edge without shadows, ${brightness.name}', (
        tester,
      ) async {
        final theme = Fluent2ThemeData.lapis(brightness)
            .copyWith(shadows: Fluent2Shadows.flat);
        final line = brightness == Brightness.dark
            ? theme.colors.neutralStroke2
            : theme.colors.neutralStroke1;
        expect(await _edge(tester, theme, part()), {_rgba(line)});
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
