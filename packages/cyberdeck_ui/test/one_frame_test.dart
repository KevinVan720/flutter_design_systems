// A focused field has one frame, whatever mark the theme gives the focus, and
// what opens over a page has a line all the way round it, also where the cards
// are held by their corners alone.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _part = Key('part');
const _size = Size(800, 700);

const _plain = CyberdeckEffects(
  grid: CyberdeckGrid.off,
  frameBrackets: false,
  connectors: false,
  hazardStripes: false,
  rulerTicks: false,
  sectionIndices: false,
);

final _screen = GlobalKey();

Future<ByteData> _shot(WidgetTester tester) async =>
    (await tester.runAsync(() async {
      final image =
          await (_screen.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage();
      final bytes = await image.toByteData();
      image.dispose();
      return bytes;
    }))!;

int _at(ByteData picture, num x, num y) =>
    picture.getUint32((y.toInt() * _size.width.toInt() + x.toInt()) * 4);

/// How far two colours are from each other, their three channels together.
int _apart(int a, int b) => [
  for (final shift in const [8, 16, 24])
    ((a >> shift & 0xFF) - (b >> shift & 0xFF)).abs(),
].reduce((sum, channel) => sum + channel);

Future<void> _show(
  WidgetTester tester,
  Brightness brightness,
  CyberdeckThemeData theme,
  Widget part,
) async {
  tester.view
    ..physicalSize = _size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _screen,
      child: CyberdeckApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(60, 40, 60, 0),
            child: SizedBox(
              width: 340,
              child: KeyedSubtree(key: _part, child: part),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _leave(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

final Map<String, Widget Function()> _fields = {
  'text field': () => const CyberdeckTextField(autofocus: true),
  'message field': () =>
      const CyberdeckTextField(autofocus: true, minLines: 1, maxLines: 6),
  'select': () => CyberdeckSelect<int>(
    items: const [CyberdeckSelectItem(value: 0, label: Text('Draft'))],
    value: 0,
    onChanged: (_) {},
  ),
  'date picker': () => CyberdeckDatePicker(
    value: DateTime(2026, 11, 20),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    onChanged: (_) {},
  ),
};

void main() {
  for (final MapEntry(key: name, value: field) in _fields.entries) {
    testWidgets('a focused $name has one frame', (tester) async {
      for (final brightness in Brightness.values) {
        final theme = CyberdeckThemeData(
          colors: CyberdeckThemeData.of(brightness).colors,
          focusIndicator: CyberdeckFocus.outline,
          effects: _plain,
        );
        await _show(tester, brightness, theme, field());
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        final picture = await _shot(tester);
        final box = tester.getRect(find.byKey(_part));
        // Along the middle of its height, from the page into the field: page,
        // frame, field. A frame in a frame has the page again between its two.
        final page = _at(picture, box.left - 20, box.center.dy);
        final seen = [
          for (var x = box.left - 20; x < box.left + 8; x++)
            _at(picture, x, box.center.dy),
        ];
        final from = seen.indexWhere((colour) => colour != page);
        expect(from, isNonNegative, reason: '${brightness.name}: no frame');
        expect(
          seen.skip(from),
          isNot(contains(page)),
          reason: '${brightness.name}: a second frame',
        );
        await _leave(tester);
      }
    });
  }

  testWidgets('a calendar opened over a page has a line round it where the '
      'cards have their corners alone', (tester) async {
    for (final brightness in Brightness.values) {
      final theme = CyberdeckThemeData(
        colors: CyberdeckThemeData.of(brightness).colors,
        effects: _plain,
        cardStyle: const CyberdeckStyle(
          shape: WidgetStatePropertyAll(
            CyberdeckCutBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              line: CyberdeckLineStyle.brackets,
            ),
          ),
        ),
      );
      await _show(tester, brightness, theme, _fields['date picker']!());
      await tester.tap(find.byKey(_part));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final box = tester.getRect(find.byType(CyberdeckCalendar));
      final picture = await _shot(tester);
      final edge = {
        for (var y = box.top + 24; y < box.bottom - 24; y++)
          _at(picture, box.left, y),
      };
      final inside = _at(picture, box.left + 6, box.center.dy);
      expect(edge, hasLength(1), reason: '${brightness.name}: $edge');
      // Its line, not the fill's own soft edge.
      expect(
        _apart(edge.single, inside),
        greaterThan(90),
        reason: brightness.name,
      );
      await _leave(tester);
    }
  });
}
