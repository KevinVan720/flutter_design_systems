// In a browser the signs of the keyboard have a font, in the look's text and in an app's typeface.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart'
    show debugRawKeySignsOverride, rawKeySignsFamily;
import 'package:ui_core_test/key_signs.dart';

void main() {
  Widget app(Widget home, {TextStyle? textStyle}) => WidgetsApp(
    color: const Color(0xFF0088FF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    builder: (context, child) => GlassHost(textStyle: textStyle, child: child!),
    home: home,
  );
  testKeySigns(
    app: app,
    ownTypeface: (home) =>
        app(home, textStyle: const TextStyle(fontFamily: 'Mine')),
    parts: () => [
      const GlassKeyCap(child: Text('⌘')),
      GlassCodeBlock('⌘S', copyable: false),
      GlassCodeBlock(
        '⌘S',
        copyable: false,
        style: const TextStyle(fontFamily: 'Mine Mono'),
      ),
    ],
  );

  // The families of every text with ⌘ in it, the first that is tried first.
  Future<List<List<String>>> families(WidgetTester t, Widget page) async {
    debugRawKeySignsOverride = true;
    addTearDown(() => debugRawKeySignsOverride = null);
    await t.pumpWidget(page);
    await t.pumpAndSettle();
    final found = <List<String>>[];
    void visit(InlineSpan span, TextStyle over) {
      final style = over.merge(span.style);
      if (span is! TextSpan) return;
      if (span.text?.contains('⌘') ?? false) {
        found.add([?style.fontFamily, ...?style.fontFamilyFallback]);
      }
      span.children?.forEach((child) => visit(child, style));
    }

    for (final paragraph
        in t.allRenderObjects.whereType<RenderParagraph>().toSet()) {
      visit(paragraph.text, const TextStyle());
    }
    return found;
  }

  const keys = Center(child: Text('⌘S'));

  testWidgets("a typeface that a package brings keeps the signs' font", (
    t,
  ) async {
    const style = TextStyle(fontFamily: 'Mine', package: 'mine');
    expect(await families(t, app(keys, textStyle: style)), [
      ['packages/mine/Mine', rawKeySignsFamily],
    ]);
  });

  testWidgets("an app's own fallbacks come before the signs' font", (t) async {
    const style = TextStyle(fontFamily: 'Mine', fontFamilyFallback: ['Other']);
    expect(await families(t, app(keys, textStyle: style)), [
      ['Mine', 'Other', rawKeySignsFamily],
    ]);
  });

  testWidgets("a code block's font from a package keeps them too", (t) async {
    final code = GlassCodeBlock(
      '⌘S',
      copyable: false,
      style: const TextStyle(
        fontFamily: 'Mine Mono',
        fontFamilyFallback: ['Other Mono'],
        package: 'mine',
      ),
    );
    expect(await families(t, app(Center(child: code))), [
      [
        'packages/mine/Mine Mono',
        'packages/mine/Other Mono',
        rawKeySignsFamily,
      ],
    ]);
  });
}
