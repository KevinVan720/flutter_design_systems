/// A test for a design system's text fields: a hint that is too long must stay
/// inside the empty field.
///
/// ```dart
/// testHint(
///   app: (home) => PlannerApp(home: home),
///   field: (hint, minLines, maxLines) => PlannerTextField(
///     hintText: hint,
///     minLines: minLines,
///     maxLines: maxLines,
///   ),
/// );
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that a long hint stays inside an empty text field, of one line or of
/// several, also with text of 200 %. The field can grow with the hint or cut it
/// off.
///
/// [app] puts a home page in the design system's app. [field] builds the text
/// field with a hint, the `minLines` and the `maxLines`; return null for a
/// field that the design system doesn't have.
void testHint({
  required Widget Function(Widget home) app,
  required Widget? Function(String hint, int? minLines, int? maxLines) field,
}) {
  for (final (name, minLines, maxLines) in const [
    ('of one line', null, 1),
    ('of four lines', null, 4),
    ('that grows from one line', 1, 6),
    ('that grows from three lines', 3, 6),
    ('that grows without an end', null, null),
  ]) {
    final made = field(_long, minLines, maxLines);
    if (made == null) continue;
    testWidgets('a long hint stays in a field $name', (tester) async {
      // Room for a field as tall as its hint in large text.
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final scale in const [1.0, 2.0]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpWidget(
          app(
            Center(
              child: SizedBox(
                width: 220,
                child: KeyedSubtree(key: _field, child: made),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        final box = tester.getRect(find.byKey(_field)).inflate(.5);
        final hint = tester.getRect(_said.last);
        final at = 'in text of ${(scale * 100).round()} %';
        expect(hint.top, greaterThanOrEqualTo(box.top), reason: at);
        expect(
          hint.bottom,
          lessThanOrEqualTo(box.bottom),
          reason: 'It runs out under the field $at.',
        );
      }
    });
  }
}

const _field = ValueKey<String>('ui_core_test field');

const _long =
    'Write a message, or type @ to ask an agent for a shorter introduction to '
    'the field guide and its captions';

// As the design system writes it, in capitals too.
final Finder _said = find.textContaining(
  RegExp(RegExp.escape(_long), caseSensitive: false),
  findRichText: true,
);
