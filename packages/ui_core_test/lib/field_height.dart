/// A test a design system runs on every field that holds one line: a text field,
/// a search field, a select, a combobox, a tag input, a date field, and each of
/// them again with what may stand in it.
///
/// Fields stand beside each other in a row and under each other in a form, so they
/// have one height. A button in a field takes the field's height, however large
/// its target is elsewhere; so do a tag, a cross that clears the words, the eye of
/// a password. It holds at the sizes for a finger and for a pointer: where the
/// theme holds these, make it inside `app`.
///
/// ```dart
/// testFieldHeight(
///   loadFonts: () => loadFontManifest(package: 'planner_ui'),
///   app: (child) => PlannerApp(home: child),
///   fields: {
///     'text field': () => const PlannerTextField(),
///     'text field with a button': () => PlannerTextField(
///       trailing: PlannerIconButton(semanticLabel: 'Send', onPressed: () {}),
///     ),
///     'tag input with a tag': () => PlannerTagInput(
///       options: const ['Hall'],
///       values: const ['Hall'],
///       onChanged: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that all [fields] are as high as the first of them, with a finger and
/// with a pointer. Each is one line high, without a label, a help and an error, so
/// that the widget is the field alone, and stands where it may be as high as it
/// likes.
///
/// Fields that a design system draws in a height of their own, as a search bar is
/// in many, belong in a second call: they are as high as each other, with words
/// in them and without.
///
/// [loadFonts] loads the design system's own fonts first
/// (`loadFontManifest(package: …)`), whose lines may be higher than the test's.
void testFieldHeight({
  required Widget Function(Widget child) app,
  required Map<String, Widget Function()> fields,
  required Future<void> Function() loadFonts,
}) {
  assert(fields.length > 1, 'Name the fields that are as high as each other.');
  final first = fields.keys.first;
  setUpAll(loadFonts);
  testWidgets(
    'fields are as high as a $first',
    (tester) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final high = <String, double>{};
      for (final MapEntry(key: name, value: field) in fields.entries) {
        final box = GlobalKey();
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          app(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [KeyedSubtree(key: box, child: field())],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        high[name] = tester.getSize(find.byKey(box)).height;
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      final line = high[first]!;
      expect(
        [
          for (final MapEntry(key: name, value: height) in high.entries)
            if ((height - line).abs() > .5)
              '$name: ${height.toStringAsFixed(1)}',
        ],
        isEmpty,
        reason: 'The $first is ${line.toStringAsFixed(1)} high',
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );
}
