import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';

// The families that reach the paragraph that says [words].
({String? family, List<String>? fallback}) _drawn(
  WidgetTester tester,
  String words,
) {
  TextStyle? found;
  for (final box in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    final outer = box.text.style ?? const TextStyle();
    box.text.visitChildren((span) {
      if (span is TextSpan && span.text == words) {
        found = outer.merge(span.style);
        return false;
      }
      return true;
    });
  }
  return (family: found?.fontFamily, fallback: found?.fontFamilyFallback);
}

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  BacklitThemeData? theme,
}) async {
  await tester.pumpWidget(
    BacklitApp(
      theme: theme ?? BacklitThemeData.light(),
      home: Center(child: SizedBox(width: 300, child: child)),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  const own = TextStyle(fontFamily: 'Inter', fontFamilyFallback: ['Noto']);

  testWidgets("words are in the look's own face", (tester) async {
    await _show(tester, const Text('Studio map'));
    expect(
      _drawn(tester, 'Studio map').family,
      'packages/backlit_ui/Hanken Grotesk',
    );
  });

  testWidgets("an app's own font keeps its name inside the look", (
    tester,
  ) async {
    await _show(tester, const Text('Studio map', style: own));
    final words = _drawn(tester, 'Studio map');
    expect(words.family, 'Inter');
    expect(words.fallback, ['Noto']);
  });

  testWidgets('and one that a package brings', (tester) async {
    await _show(
      tester,
      const Text(
        'Studio map',
        style: TextStyle(fontFamily: 'Inter', package: 'my_fonts'),
      ),
    );
    expect(_drawn(tester, 'Studio map').family, 'packages/my_fonts/Inter');
  });

  testWidgets("a part's style and a kind's style name it too", (tester) async {
    const style = BacklitStyle(textStyle: WidgetStatePropertyAll(own));
    await _show(
      tester,
      BacklitButton(style: style, onPressed: () {}, child: const Text('Save')),
    );
    expect(_drawn(tester, 'Save').family, 'Inter');
    await _show(
      tester,
      BacklitButton(onPressed: () {}, child: const Text('Save')),
      theme: BacklitThemeData.light().copyWith(buttonStyle: style),
    );
    expect(_drawn(tester, 'Save').family, 'Inter');
    await _show(
      tester,
      const BacklitTextField(style: style, labelText: 'Name'),
    );
    final words = tester.widget<EditableText>(find.byType(EditableText));
    expect(words.style.fontFamily, 'Inter');
  });

  testWidgets('code stands in a face with one width', (tester) async {
    await tester.runAsync(backlitLoadFonts);
    double widthOf(String text) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontFamily: 'packages/backlit_ui/Overpass Mono',
            fontSize: 14,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      addTearDown(painter.dispose);
      return painter.width;
    }

    await _show(tester, const BacklitCodeBlock(code: 'iiii'));
    expect(_drawn(tester, 'iiii').family, 'packages/backlit_ui/Overpass Mono');
    expect(widthOf('iiii'), widthOf('WWWW'));
    expect(widthOf('→│─┐'), widthOf('WWWW'));
  });
}
