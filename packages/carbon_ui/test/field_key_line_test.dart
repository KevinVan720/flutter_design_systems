// The key at the end of a field that grows stands on the line of its words, in
// large text too.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('the key of an empty field that grows, at $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        CarbonApp(
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: Center(
              child: SizedBox(
                width: 360,
                child: CarbonTextField(
                  hintText: 'Message',
                  minLines: 1,
                  maxLines: 6,
                  trailing: CarbonIconButton(
                    icon: const SizedBox.square(
                      key: Key('sign'),
                      dimension: 16,
                    ),
                    semanticLabel: 'Speak',
                    onPressed: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = tester.getRect(find.byType(CarbonTextField));
      final sign = tester.getCenter(find.byKey(const Key('sign'))).dy;
      expect(sign, moreOrLessEquals(field.center.dy, epsilon: 1));
      // The middle of the words' box is a little under that of their capitals,
      // the more so the larger they are.
      expect(
        sign,
        moreOrLessEquals(
          tester.getCenter(find.text('Message')).dy,
          epsilon: 2 * scale,
        ),
      );
    });
  }
}
