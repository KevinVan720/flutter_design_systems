// A field with `maxLines`: its box is as high as its words, from `lines` up to
// `maxLines`, and scrolls from there on. Without it the box keeps its lines.
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

String _lines(int count) =>
    [for (var i = 1; i <= count; i++) 'Line $i'].join('\n');

const _box = ValueKey('field');

Future<void> _show(
  WidgetTester tester,
  Widget field, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(402, 1400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RetroDesktopApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 300,
              child: KeyedSubtree(key: _box, child: field),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double _height(WidgetTester tester) => tester.getSize(find.byKey(_box)).height;

double _hidden(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byType(EditableText),
        matching: find.byType(Scrollable),
      ),
    )
    .position
    .maxScrollExtent;

void main() {
  for (final (scale, direction) in const [
    (1.0, TextDirection.ltr),
    (2.0, TextDirection.ltr),
    (1.0, TextDirection.rtl),
  ]) {
    testWidgets('a field grows with its words up to its most lines, then '
        'scrolls (text $scale, ${direction.name})', (tester) async {
      Future<double> tall(int count, {int? maxLines = 6}) async {
        await _show(
          tester,
          RetroDesktopTextField(
            key: ValueKey((count, maxLines)),
            initialValue: _lines(count),
            maxLines: maxLines,
          ),
          scale: scale,
          direction: direction,
        );
        return _height(tester);
      }

      final one = await tall(1);
      expect(one, await tall(1, maxLines: null), reason: 'one line as ever');
      final two = await tall(2), three = await tall(3), six = await tall(6);
      final line = three - two;
      expect(line, greaterThanOrEqualTo(14 * scale));
      expect(six - three, closeTo(3 * line, 1));
      expect(_hidden(tester), 0);
      expect(await tall(9), closeTo(six, 0.5));
      expect(_hidden(tester), closeTo(3 * line, 2));
    });
  }

  testWidgets('a text area grows from its lines', (tester) async {
    Future<double> tall(int count, {int? maxLines}) async {
      await _show(
        tester,
        RetroDesktopTextArea(
          key: ValueKey((count, maxLines)),
          initialValue: _lines(count),
          lines: 3,
          maxLines: maxLines,
        ),
      );
      return _height(tester);
    }

    final own = await tall(1);
    expect(await tall(1, maxLines: 5), own);
    expect(await tall(3, maxLines: 5), own);
    final five = await tall(5, maxLines: 5);
    expect(five, greaterThan(own));
    expect(await tall(8, maxLines: 5), closeTo(five, 0.5));
    expect(await tall(8), own, reason: 'without it the box keeps its lines');
  });

  testWidgets('a hint of two lines has both', (tester) async {
    const hint = 'Write to everybody on this project, or to one with an @';
    await _show(tester, const RetroDesktopTextField(hintText: hint));
    final one = _height(tester);
    await _show(
      tester,
      const RetroDesktopTextField(
        key: ValueKey('grows'),
        hintText: hint,
        maxLines: 6,
      ),
    );
    expect(_height(tester), greaterThan(one + 10));
    final words = tester.renderObject<RenderParagraph>(find.text(hint));
    expect(words.didExceedMaxLines, isFalse);
  });

  testWidgets('its icon keeps to the first line, what stands at its end to the '
      'last', (tester) async {
    Future<(Rect, Rect, Rect)> places(int count) async {
      await _show(
        tester,
        RetroDesktopTextField(
          key: ValueKey(count),
          initialValue: _lines(count),
          maxLines: 6,
          leading: const Icon(RetroDesktopGlyphs.search),
          trailing: const RetroDesktopKbd('/'),
        ),
      );
      return (
        tester.getRect(find.byType(Icon)),
        tester.getRect(find.byType(RetroDesktopKbd)),
        tester.getRect(find.byKey(_box)),
      );
    }

    final (icon1, key1, box1) = await places(1);
    final (icon4, key4, box4) = await places(4);
    expect(icon4.center.dy - box4.top, closeTo(icon1.center.dy - box1.top, .5));
    expect(
      box4.bottom - key4.center.dy,
      closeTo(box1.bottom - key1.center.dy, .5),
    );
  });

  test('it is no less than the lines the box has', () {
    expect(
      () => RetroDesktopTextArea(lines: 4, maxLines: 3),
      throwsAssertionError,
    );
    expect(
      () => RetroDesktopTextField(obscureText: true, maxLines: 3),
      throwsAssertionError,
    );
  });
}
