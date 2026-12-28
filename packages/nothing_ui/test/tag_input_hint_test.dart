import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

// The hint of an empty tag field has the field's whole width; it was cut to the
// least width of the line that is typed after the tags.
void main() {
  setUpAll(nothingLoadFonts);

  testWidgets('an empty tag field shows its whole hint', (tester) async {
    const hint = 'An agent, a teammate or a few';
    var values = <String>[];
    await tester.pumpWidget(
      NothingApp(
        home: Center(
          child: SizedBox(
            width: 400,
            child: StatefulBuilder(
              builder: (context, set) => NothingTagInput<String>(
                values: values,
                options: const ['Quill', 'Tally'],
                hintText: hint,
                onChanged: (next) => set(() => values = next),
              ),
            ),
          ),
        ),
      ),
    );
    final words = tester.renderObject<RenderBox>(find.text(hint));
    expect(
      words.size.width,
      greaterThanOrEqualTo(words.getMaxIntrinsicWidth(double.infinity)),
    );

    // The line stays the one that is typed in as the first tag comes.
    await tester.tap(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), 'Quill');
    await tester.pumpAndSettle();
    final line = tester.state(find.byType(EditableText));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(values, ['Quill']);
    expect(tester.state(find.byType(EditableText)), same(line));
    expect(find.text(hint), findsNothing);
  });
}
