// A message that grows near the foot of a page that scrolls: the page keeps the
// whole composer in sight, its send button under the words too.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const height = 420.0;

  Future<void> show(
    WidgetTester tester,
    Fluent2ComposerAppearance style, {
    double window = height,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(700, window);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Fluent2App(
        home: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: window - 60),
              Fluent2Composer(style: style, onSend: (_) {}),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final style in Fluent2ComposerAppearance.values) {
    for (final lines in [3, 6]) {
      testWidgets('${style.name}: $lines lines and the button in sight', (
        tester,
      ) async {
        await show(tester, style);
        await tester.tap(find.byType(EditableText));
        await tester.pump();
        for (var line = 1; line <= lines; line++) {
          await tester.enterText(
            find.byType(EditableText),
            List.filled(line, 'A line').join('\n'),
          );
          await tester.pumpAndSettle();
        }
        final send = tester.getRect(find.bySemanticsLabel('Send'));
        expect(send.height, greaterThan(20));
        expect(send.bottom, lessThanOrEqualTo(height));
        expect(
          tester.getRect(find.byType(Fluent2Composer)).bottom,
          lessThanOrEqualTo(height - 8),
        );
      });
    }
  }

  testWidgets('a page lower than the composer goes by the caret', (
    tester,
  ) async {
    await show(tester, Fluent2ComposerAppearance.messages, window: 100);
    await tester.enterText(
      find.byType(EditableText),
      List.filled(6, 'A line').join('\n'),
    );
    await tester.pumpAndSettle();
    final editable = tester
        .state<EditableTextState>(find.byType(EditableText))
        .renderEditable;
    final caret = editable.localToGlobal(
      editable
          .getLocalRectForCaret(
            TextPosition(offset: editable.text!.toPlainText().length),
          )
          .bottomLeft,
    );
    expect(caret.dy, inInclusiveRange(0, 100));
  });
}
