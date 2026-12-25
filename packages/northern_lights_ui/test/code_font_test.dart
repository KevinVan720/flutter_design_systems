import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:northern_lights_ui/src/parts/code_block.dart';

void main() {
  setUpAll(() async {
    await auroraLoadFonts();
    await warmUpNorthernLights();
  });

  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    AuroraApp(
      theme: AuroraThemeData.dark(),
      home: Center(child: child),
    ),
  );

  RenderParagraph line(WidgetTester tester, String text) => tester
      .renderObjectList<RenderParagraph>(find.byType(RichText))
      .singleWhere((paragraph) => paragraph.text.toPlainText() == text);

  testWidgets('Every sign of code takes the same width', (tester) async {
    const lines = ['iiii', 'WWWW', '=> {', 'éß│→'];
    await show(tester, AuroraCodeBlock(lines.join('\n')));
    for (final text in lines) {
      expect(
        line(tester, text).getMaxIntrinsicWidth(double.infinity),
        moreOrLessEquals(4 * 0.6 * 13, epsilon: 0.6),
        reason: text,
      );
    }
  });

  testWidgets("An app's own family wins", (tester) async {
    const own = TextStyle(fontFamily: 'Own Mono');
    await show(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AuroraCodeBlock(
            'code',
            style: const AuroraStyle(textStyle: WidgetStatePropertyAll(own)),
          ),
          AuroraButton(
            onPressed: () {},
            style: const AuroraStyle(textStyle: WidgetStatePropertyAll(own)),
            child: const Text('Words'),
          ),
        ],
      ),
    );
    for (final text in ['code', 'Words']) {
      expect(
        line(tester, text).text.style?.fontFamily,
        'Own Mono',
        reason: text,
      );
    }
  });
}
