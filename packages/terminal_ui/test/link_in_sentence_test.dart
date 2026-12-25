// A link in a sentence keeps the line's height and grows once with the reader's
// text; alone it keeps its touch target.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => TermApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

Widget _sentence(Widget mark) => SizedBox(
  width: 600,
  child: Text.rich(
    TextSpan(
      children: [
        const TextSpan(text: 'A photo that is 4,800 pixels wide'),
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: mark,
        ),
        const TextSpan(text: ', and a phone shows it at 390.'),
      ],
    ),
    key: const ValueKey('sentence'),
    style: _style,
  ),
);

void main() {
  setUpAll(termLoadFonts);

  for (final scale in [1.0, 2.0]) {
    testWidgets('a mark in a sentence keeps its line at text size $scale', (
      tester,
    ) async {
      final sentence = find.byKey(const ValueKey('sentence'));
      await tester.pumpWidget(_app(_sentence(const SizedBox()), scale: scale));
      await tester.pumpAndSettle();
      final plain = tester.getSize(sentence).height;
      await tester.pumpWidget(
        _app(
          _sentence(TermLink(label: const Text('[3]'), onPressed: () {})),
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(sentence).height,
        moreOrLessEquals(plain, epsilon: 1),
      );
      final link = tester.getRect(find.byType(TermLink));
      expect(link.width, lessThan(36 * scale));
      expect(link.width, greaterThan(6 * scale));
    });
  }

  testWidgets('the same link alone keeps its touch target', (tester) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: TermLink(label: const Text('[3]'), onPressed: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(TermLink)).height,
      greaterThanOrEqualTo(40),
    );
  });
}
