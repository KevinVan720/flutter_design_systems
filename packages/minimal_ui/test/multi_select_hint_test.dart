import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  testWidgets('a multi-select shows its whole hint while nothing is chosen', (
    tester,
  ) async {
    const hint = 'An agent, a teammate';
    var values = <String>[];
    await tester.pumpWidget(
      MinimalApp(
        home: Center(
          child: SizedBox(
            width: 480,
            child: StatefulBuilder(
              builder: (context, setState) => MinimalMultiSelect<String>(
                labelText: 'To',
                hintText: hint,
                options: const ['Ana', 'Ben'],
                values: values,
                onChanged: (chosen) => setState(() => values = chosen),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(hint), matching: find.byType(RichText)),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(paragraph.size.width, greaterThan(240));

    // With one chosen, the entry stands beside its tag.
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana'));
    await tester.pumpAndSettle();
    expect(values, ['Ana']);
    expect(tester.getSize(find.byType(EditableText)).width, lessThan(240));
  });
}
