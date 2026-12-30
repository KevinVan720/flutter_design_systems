// A chart's months on a phone: an initial each, and where the names are
// numbers, as in Chinese, the whole number. Cut to one character, October,
// November and December read alike.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

void main() {
  for (final (language, names, seen) in [
    (
      'Chinese',
      [for (var month = 1; month <= 12; month++) '$month月'],
      [for (var month = 1; month <= 12; month++) '$month'],
    ),
    ('English', ['Jan', 'Feb', 'Oct'], ['J', 'F', 'O']),
  ]) {
    for (final wide in [false, true]) {
      testWidgets('$language, ${wide ? 'a computer' : 'a phone'}', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(wide ? 1440 : 402, 800);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          FrostedApp(
            home: Center(child: FrostedMonthsAxis(months: names, endInset: 0)),
          ),
        );
        expect([
          for (final text in tester.widgetList<Text>(
            find.descendant(
              of: find.byType(FrostedMonthsAxis),
              matching: find.byType(Text),
            ),
          ))
            text.data,
        ], wide ? names : seen);
      });
    }
  }
}
