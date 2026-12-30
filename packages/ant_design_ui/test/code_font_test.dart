import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(antLoadFonts);

  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    AntApp(
      theme: AntThemeData.dark(),
      home: Center(child: child),
    ),
  );

  RenderParagraph line(WidgetTester tester, String text) => tester
      .renderObjectList<RenderParagraph>(find.byType(RichText))
      .singleWhere((paragraph) => paragraph.text.toPlainText() == text);

  testWidgets('Every sign of code takes the same width', (tester) async {
    const lines = ['iiii', 'WWWW', '=> {', 'éß│→'];
    await show(tester, AntCodeBlock(lines.join('\n')));
    for (final text in lines) {
      expect(
        line(tester, text).getMaxIntrinsicWidth(double.infinity),
        moreOrLessEquals(4 * 0.602 * 14, epsilon: 0.6),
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
          AntCodeBlock(
            'code',
            style: const AntStyle(textStyle: WidgetStatePropertyAll(own)),
          ),
          AntButton(
            onPressed: () {},
            style: const AntStyle(textStyle: WidgetStatePropertyAll(own)),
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
