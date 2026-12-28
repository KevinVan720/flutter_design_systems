import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

// A hint too long for an empty field ends in an ellipsis inside its box.
void main() {
  for (final (name, minLines, maxLines) in const [
    ('that grows', 1, 6),
    ('of two lines that grows', 2, 6),
    ('without an end', null, null),
  ]) {
    testWidgets('a long hint stays in a field $name', (tester) async {
      await tester.pumpWidget(
        SketchApp(
          home: Center(
            child: SizedBox(
              width: 180,
              child: SketchTextField(
                semanticLabel: 'Message',
                hintText: 'Write a message, or type @ to ask an agent for help',
                minLines: minLines,
                maxLines: maxLines,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = tester.getRect(find.byType(SketchTextField));
      final hint = tester.getRect(find.textContaining('Write a message'));
      expect(hint.top, greaterThanOrEqualTo(field.top));
      expect(hint.bottom, lessThanOrEqualTo(field.bottom));
    });
  }
}
