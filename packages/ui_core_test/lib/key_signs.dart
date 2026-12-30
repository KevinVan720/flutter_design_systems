/// A test for the symbols of a keyboard (⌘ ⇧ ⌥ ⌃ ↵) in a browser: the text of a
/// design system must have a font for them, also when an app uses its own font.
///
/// ```dart
/// testKeySigns(
///   app: (home) => PlannerApp(home: home),
///   ownTypeface: (home) => PlannerApp(typeface: 'Mine', home: home),
///   parts: () => [const PlannerKbd('⌘')],
/// );
/// ```
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// Tests that each text with a keyboard symbol uses, in a browser, ui_core's
/// font for these symbols (`rawKeySignsFamily`) as its last fallback. Without
/// it, a browser draws boxes until it has loaded a font.
///
/// [app] puts a home page in the design system's app. [ownTypeface] does the
/// same with a theme that uses the app's own font, called `Mine`. [parts]
/// builds the components that show keys, each with a ⌘ as text.
void testKeySigns({
  required Widget Function(Widget home) app,
  required Widget Function(Widget home) ownTypeface,
  List<Widget> Function()? parts,
}) {
  Future<List<(String, List<String?>)>> signs(
    WidgetTester tester,
    Widget Function(Widget home) app,
  ) async {
    await tester.pumpWidget(
      app(
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [const Text('Save ⌘S'), ...?parts?.call()],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final found = <(String, List<String?>)>[];
    void visit(InlineSpan span, TextStyle over) {
      final style = over.merge(span.style);
      if (span is! TextSpan) return;
      final text = span.text;
      if (text != null && text.contains('⌘')) {
        found.add((text, [style.fontFamily, ...?style.fontFamilyFallback]));
      }
      for (final child in span.children ?? const <InlineSpan>[]) {
        visit(child, style);
      }
    }

    for (final object in tester.allRenderObjects) {
      if (object is RenderParagraph) visit(object.text, const TextStyle());
    }
    return found;
  }

  for (final (name, make, own) in [
    ("the design system's own typefaces", app, false),
    ("an app's typeface", ownTypeface, true),
  ]) {
    testWidgets('$name have the signs of the keyboard in a browser', (
      tester,
    ) async {
      debugRawKeySignsOverride = true;
      addTearDown(() => debugRawKeySignsOverride = null);
      final found = await signs(tester, make);
      expect(
        found.length,
        greaterThan(parts?.call().length ?? 0),
        reason: 'A part draws no ⌘ as text.',
      );
      for (final (text, families) in found) {
        expect(
          families.last,
          rawKeySignsFamily,
          reason: '"$text" ends on $families.',
        );
      }
      if (own) {
        expect(
          [for (final (_, families) in found) families.first],
          contains('Mine'),
          reason: 'The text is not in the typeface of the app.',
        );
      }
    });
  }
}
