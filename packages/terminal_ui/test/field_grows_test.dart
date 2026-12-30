// A field with `maxLines`: its frame is as high as its words, line by line, from
// `lines` up to `maxLines`, and scrolls from there on. Without it the frame
// keeps its lines.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

String _lines(int count) =>
    [for (var i = 1; i <= count; i++) 'line $i'].join('\n');

const _field = ValueKey('field');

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
    TermApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: KeyedSubtree(key: _field, child: field),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double _height(WidgetTester tester) =>
    tester.getSize(find.byKey(_field)).height;

double _hidden(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byType(EditableText),
        matching: find.byType(Scrollable),
      ),
    )
    .position
    .maxScrollExtent;

double _line(WidgetTester tester) =>
    tester.element(find.byType(EditableText)).termGrid.lineHeight;

void main() {
  for (final (scale, direction) in const [
    (1.0, TextDirection.ltr),
    (2.0, TextDirection.ltr),
    (1.0, TextDirection.rtl),
  ]) {
    testWidgets('a frame grows with its words up to its most lines, then '
        'scrolls (text $scale, ${direction.name})', (tester) async {
      await _show(
        tester,
        const TermTextField(
          prompt: Text('>'),
          maxLines: 4,
          suffix: SizedBox.square(key: Key('send'), dimension: 12),
        ),
        scale: scale,
        direction: direction,
      );
      final line = _line(tester);
      for (final (count, shown) in const [(1, 1), (2, 2), (4, 4), (7, 4)]) {
        await tester.enterText(find.byType(EditableText), _lines(count));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          _height(tester),
          closeTo(line * (shown + 2), .5),
          reason: '$count lines',
        );
        expect(_hidden(tester) > 1, count > shown, reason: '$count lines');
        final frame = tester.getRect(find.byKey(_field));
        // The sign before the words keeps to the first line, the one after
        // them to the last.
        expect(
          tester.getCenter(find.text('>')).dy,
          closeTo(frame.top + line * 1.5, 1),
          reason: '$count lines',
        );
        expect(
          tester.getCenter(find.byKey(const Key('send'))).dy,
          closeTo(frame.bottom - line * 1.5, 1),
          reason: '$count lines',
        );
      }
    });
  }

  testWidgets('a word too long for the line takes the next one', (
    tester,
  ) async {
    await _show(tester, const TermTextField(maxLines: 6));
    final one = _height(tester);
    await tester.enterText(find.byType(EditableText), 'walk ' * 20);
    await tester.pumpAndSettle();
    expect(_height(tester), greaterThan(one));
    expect(_hidden(tester), 0);
  });

  testWidgets('a tap at the foot of a grown frame reaches the field', (
    tester,
  ) async {
    await _show(tester, const TermTextField(maxLines: 6));
    await tester.enterText(find.byType(EditableText), _lines(3));
    tester.testTextInput.hide();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final frame = tester.getRect(find.byKey(_field));
    await tester.tapAt(Offset(frame.center.dx, frame.bottom - 3));
    await tester.pumpAndSettle();
    final input = tester.state<EditableTextState>(find.byType(EditableText));
    expect(input.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('without it a frame keeps its lines', (tester) async {
    await _show(tester, const TermTextField(lines: 2));
    final before = _height(tester);
    await tester.enterText(find.byType(EditableText), _lines(5));
    await tester.pumpAndSettle();
    expect(_height(tester), before);
    expect(_hidden(tester), greaterThan(1));
  });
}
