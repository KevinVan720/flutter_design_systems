// An empty tag input's hint has the whole window to stand in; with tags in it
// the entry keeps to what is left of the line.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _hint = 'An agent, a teammate or several';

Widget _input(List<String> values) => ApplianceApp(
  home: ApplianceScreen(
    body: Center(
      child: SizedBox(
        width: 600,
        child: ApplianceTagInput<String>(
          values: values,
          displayStringForOption: (value) => value,
          hintText: _hint,
          onChanged: (_) {},
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('the hint of an empty tag input is whole', (tester) async {
    await tester.pumpWidget(_input(const []));
    final said = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text(_hint),
        matching: find.byType(RichText),
        matchRoot: true,
      ),
    );
    expect(
      said.size.width,
      greaterThanOrEqualTo(said.getMaxIntrinsicWidth(double.infinity)),
    );
  });

  testWidgets('beside tags the entry keeps to the line', (tester) async {
    await tester.pumpWidget(_input(const ['Quill', 'Tally']));
    expect(tester.takeException(), isNull);
    final entry = tester.getRect(find.byType(EditableText));
    expect(entry.left, greaterThan(tester.getRect(find.text('Tally')).right));
  });
}
