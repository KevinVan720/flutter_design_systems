// A frame keeps its line on every side: a table's head, a chosen row, a changed
// line of code or a picture runs to the frame's sides, ends at the line and
// doesn't lie over it. Read back as pixels, with a line wide enough to find.

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _line = BorderSide(color: Color(0xFF00C2A8), width: 4);
const _style = CyberdeckStyle(side: WidgetStatePropertyAll(_line));

// Past the longest corner a frame is cut at.
const _corner = 16;

final _stage = GlobalKey();

final _frames = <String, Widget Function()>{
  'table': () => const CyberdeckTable(
    columns: [Text('Project'), Text('Hours')],
    rows: [
      [Text('Harbour film'), Text('24')],
      [Text('Studio map'), Text('8')],
    ],
    style: _style,
  ),
  'data table': () {
    final jobs =
        RawDataTableController<String>(
            rows: const ['Harbour film', 'Studio map'],
            rowKey: (row) => row,
            columns: const [RawDataColumn(id: 'name', label: 'Project')],
          )
          ..toggle('Studio map')
          ..toggleExpanded('Harbour film');
    addTearDown(jobs.dispose);
    return CyberdeckDataTable<String>(
      controller: jobs,
      cellBuilder: (context, row, column) => Text(row),
      detailBuilder: (context, row) => const Text('Cut by hand'),
      style: _style,
    );
  },
  'data frame': () => CyberdeckDataFrame(
    style: _style,
    children: [
      CyberdeckListTile(title: const Text('Harbour film'), onTap: () {}),
      CyberdeckListTile(title: const Text('Studio map'), onTap: () {}),
    ],
  ),
  'code block': () => const CyberdeckCodeBlock.lines([
    RawCodeLine('one'),
    RawCodeLine('two', change: RawLineChange.removed),
    RawCodeLine('three', change: RawLineChange.added),
  ], style: _style),
  'picture': () =>
      const CyberdeckMedia(semanticLabel: 'The harbour', style: _style),
  'carousel': () => CyberdeckCarousel(
    itemCount: 2,
    itemBuilder: (context, index) =>
        const ColoredBox(color: Color(0xFFB04020), child: SizedBox.expand()),
    style: _style,
  ),
  'avatar with a picture': () => const CyberdeckAvatar(
    size: 80,
    semanticLabel: 'Ada',
    style: _style,
    child: ColoredBox(color: Color(0xFFB04020), child: SizedBox.expand()),
  ),
};

/// Whether every pixel down each side of the frame is the line's.
Future<void> _expectLined(WidgetTester tester) async {
  final frame = find.byWidgetPredicate(
    (w) => switch (w) {
      DecoratedBox(
        decoration: ShapeDecoration(shape: OutlinedBorder(:final side)),
      ) =>
        side == _line,
      _ => false,
    },
  );
  expect(frame, findsOneWidget);
  final box = tester.getRect(frame);
  final image = await tester.runAsync(() async {
    final stage =
        _stage.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final picture = await stage.toImage();
    final bytes = await picture.toByteData();
    final width = picture.width;
    picture.dispose();
    return (bytes: bytes!, width: width);
  });
  Color at(int x, int y) {
    final i = (y * image!.width + x) * 4;
    final b = image.bytes;
    return Color.fromARGB(
      b.getUint8(i + 3),
      b.getUint8(i),
      b.getUint8(i + 1),
      b.getUint8(i + 2),
    );
  }

  final sides = {
    'start': [
      for (var y = box.top.ceil() + _corner; y < box.bottom - _corner; y++)
        (box.left.ceil() + 1, y),
    ],
    'end': [
      for (var y = box.top.ceil() + _corner; y < box.bottom - _corner; y++)
        (box.right.floor() - 2, y),
    ],
    'top': [
      for (var x = box.left.ceil() + _corner; x < box.right - _corner; x++)
        (x, box.top.ceil() + 1),
    ],
    'foot': [
      for (var x = box.left.ceil() + _corner; x < box.right - _corner; x++)
        (x, box.bottom.floor() - 2),
    ],
  };
  for (final MapEntry(key: side, value: places) in sides.entries) {
    expect(places, isNotEmpty);
    expect(
      places.where((place) => at(place.$1, place.$2) != _line.color),
      isEmpty,
      reason: 'the line at the $side',
    );
  }
}

void main() {
  for (final MapEntry(key: name, value: part) in _frames.entries) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'the $name keeps its line on every side, ${brightness.name}',
        (tester) async {
          tester.view.physicalSize = const Size(400, 700);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          // The clamps at the corners are drawn over the line on purpose.
          const effects = CyberdeckEffects(frameBrackets: false);
          await tester.pumpWidget(
            RepaintBoundary(
              key: _stage,
              child: CyberdeckApp(
                brightness: brightness,
                theme: CyberdeckThemeData.light(effects: effects),
                darkTheme: CyberdeckThemeData.dark(effects: effects),
                home: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: SizedBox(
                      width: 300,
                      child: Center(heightFactor: 1, child: part()),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await _expectLined(tester);

          // A row under a press too, in its lit fill.
          final row = find.byType(CyberdeckListTile);
          if (row.evaluate().isEmpty) return;
          final press = await tester.press(row.last);
          await tester.pumpAndSettle();
          await _expectLined(tester);
          await press.up();
          await tester.pumpAndSettle();
        },
      );
    }
  }
}
