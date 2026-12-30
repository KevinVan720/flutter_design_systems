/// A test a design system runs on every part a message is written in.
///
/// A message that grows at the foot of a page that scrolls stays whole in view,
/// with the button that sends it. A page scrolls to the caret alone: where the
/// button stands under the words, or the field has much room there, put a
/// `RawWholeInView` round the field.
///
/// ```dart
/// testMessageInView(
///   app: (child) => PlannerApp(home: child),
///   messageFields: {
///     'message field': (words) => PlannerTextField(
///       controller: words,
///       minLines: 1,
///       maxLines: 6,
///       trailing: const Text('Send'),
///     ),
///   },
/// );
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that each of [messageFields], at the foot of a page of [app], is whole
/// in view with one line in it and with every line more, up to six, on a phone
/// and on a computer, at 200 % text size too.
///
/// A field takes the text of the controller it is given and grows with it. Put
/// the button that sends at its end or under its words, as the design system has
/// it: the field is measured with all that is in it.
void testMessageInView({
  required Widget Function(Widget child) app,
  required Map<String, Widget Function(TextEditingController words)>
  messageFields,
}) {
  assert(messageFields.isNotEmpty, 'Name a field.');
  const height = 600.0;
  for (final MapEntry(key: name, value: field) in messageFields.entries) {
    for (final width in const [402.0, 1024.0]) {
      for (final letters in const [1.0, 2.0]) {
        final size = letters == 1 ? '' : ', letters twice as large';
        testWidgets('$name: whole in view as it grows, '
            '${width.round()} wide$size', (tester) async {
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = Size(width, height);
          tester.platformDispatcher.textScaleFactorTestValue = letters;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final words = TextEditingController();
          addTearDown(words.dispose);
          final whole = GlobalKey();
          await tester.pumpWidget(
            app(
              SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: height - 100),
                    KeyedSubtree(key: whole, child: field(words)),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          );
          final entry = find.descendant(
            of: find.byKey(whole),
            matching: find.byType(EditableText),
          );
          for (var lines = 1; lines <= 6; lines++) {
            await tester.enterText(
              entry,
              [for (var line = 1; line <= lines; line++) 'Line $line']
                  .join('\n'),
            );
            // The page goes to the caret within a tenth of a second.
            for (var i = 0; i < 6; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            final at = tester.getRect(find.byKey(whole));
            final page = tester.getRect(
              find.byType(SingleChildScrollView).first,
            );
            final said = lines == 1 ? 'one line' : '$lines lines';
            expect(
              at.bottom,
              lessThanOrEqualTo(page.bottom + .01),
              reason:
                  'With $said the field ends '
                  '${(at.bottom - page.bottom).toStringAsFixed(1)} under what '
                  'the page shows. Put a RawWholeInView round it.',
            );
            expect(
              at.top,
              greaterThanOrEqualTo(page.top - .01),
              reason: 'With $said the field begins over what the page shows.',
            );
          }
        });
      }
    }
  }
}
