// The line under the current tab can have a colour and a width of its own; its
// words, the other tabs and the strip's hairline keep theirs.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

const _orange = Color(0xFFFD8C73);

Future<void> _pump(WidgetTester tester, {MinimalStyle? style}) async {
  await tester.pumpWidget(
    MinimalApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: MinimalTabBar(
          tabs: const [Text('Code'), Text('Issues')],
          selectedIndex: 0,
          onChanged: (_) {},
          style: style,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

List<(Color?, double)> _lines(WidgetTester tester) => [
  for (final box in tester.widgetList<AnimatedContainer>(
    find.byType(AnimatedContainer),
  ))
    (
      (box.decoration as BoxDecoration?)?.color,
      box.constraints?.maxHeight ?? 0,
    ),
];

Color? _words(WidgetTester tester, String name) => tester
    .widget<RichText>(
      find.descendant(of: find.text(name), matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

void main() {
  testWidgets('a line of its own under the current tab', (tester) async {
    await _pump(tester);
    final plain = _lines(tester), words = _words(tester, 'Code');
    expect(plain.first, (words, 2));

    await _pump(
      tester,
      style: MinimalStyle(
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const BorderSide(color: _orange, width: 3)
              : null,
        ),
      ),
    );
    expect(_lines(tester), [(_orange, 3), plain.last]);
    expect(_words(tester, 'Code'), words);
  });

  testWidgets("a side for every state is the strip's hairline alone", (
    tester,
  ) async {
    await _pump(tester);
    final plain = _lines(tester);
    await _pump(
      tester,
      style: const MinimalStyle(
        side: WidgetStatePropertyAll(BorderSide(color: _orange)),
      ),
    );
    expect(_lines(tester), plain);
  });
}
