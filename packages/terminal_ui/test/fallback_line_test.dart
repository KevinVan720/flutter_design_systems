// A line in a fallback face (Arabic) is a pixel taller than the grid's: it
// takes no line more.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  setUpAll(termLoadFonts);

  testWidgets("a fold's title a pixel taller than the line stays on it", (
    tester,
  ) async {
    late double line;
    await tester.pumpWidget(
      TermApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: Builder(
            builder: (context) {
              line = context.termGrid.lineHeight;
              return TermDisclosure(
                title: SizedBox(
                  key: const Key('title'),
                  width: 90,
                  height: line + 1,
                ),
                child: const Text('steps'),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final marker = tester.getRect(find.text('▸'));
    final title = tester.getRect(find.byKey(const Key('title')));
    expect(title.center.dy, moreOrLessEquals(marker.center.dy, epsilon: 0.6));
  });

  testWidgets("a message's lines are the grid's, whatever face draws them", (
    tester,
  ) async {
    await tester.pumpWidget(
      const TermApp(home: TermMessageBubble(text: 'كيف كان أسبوعي؟')),
    );
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text('كيف كان أسبوعي؟'));
    expect(text.strutStyle?.forceStrutHeight, isTrue);
    expect(
      tester.getSize(find.byWidget(text)).height,
      tester.element(find.byWidget(text)).termGrid.lineHeight,
    );
  });
}
