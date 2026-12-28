/// Tests a design system runs on its text fields: a hint too long for an empty
/// field stays inside it.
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

/// Tests that a hint of more words than an empty text field shows ends inside
/// the field's box, on one line and on several, in fields that grow with their
/// text too, in text of 100 % and 200 %. The field may be as tall as its hint,
/// or cut the hint short.
///
/// [app] makes the design system's app with a home. [field] makes its text
/// field with a hint and the least and most lines it shows, as `TextField` takes
/// them; null for a field the design system does not have.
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
