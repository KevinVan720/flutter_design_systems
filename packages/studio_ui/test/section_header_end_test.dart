// What stands at a section header's end stands at the end of the line, however
// short the header's own words are, and an empty tag input's hint has the whole
// window to stand in.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

Widget _on(double width, Widget child) => StudioApp(
  home: StudioScreen(
    body: Center(
      child: SizedBox(width: width, child: child),
    ),
  ),
);

void main() {
  testWidgets("a section header's action ends where the line does", (
    tester,
  ) async {
    for (final words in ['Today', 'Tasks that took longer than planned']) {
      await tester.pumpWidget(
        _on(
          600,
          StudioSectionHeader(
            Text(words),
            trailing: const Text('6', key: ValueKey('count')),
          ),
        ),
      );
      final line = tester.getRect(find.byType(StudioSectionHeader));
      final count = tester.getRect(find.byKey(const ValueKey('count')));
      final groove = tester.getRect(find.byType(StudioGroove));
      expect(count.right, line.right, reason: words);
      expect(count.left - groove.right, 8, reason: words);
    }
  });

  testWidgets('long words wrap before the action', (tester) async {
    await tester.pumpWidget(
      _on(
        220,
        const StudioSectionHeader(
          Text('Tasks that took longer than planned'),
          trailing: Text('6'),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets("an empty tag input's hint is whole", (tester) async {
    const hint = 'An agent, a teammate or several';
    await tester.pumpWidget(
      _on(
        600,
        StudioTagInput<String>(
          values: const [],
          labelOf: (value) => value,
          hintText: hint,
          onChanged: (_) {},
        ),
      ),
    );
    final said = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text(hint),
        matching: find.byType(RichText),
        matchRoot: true,
      ),
    );
    expect(
      said.size.width,
      greaterThanOrEqualTo(said.getMaxIntrinsicWidth(double.infinity)),
    );
  });
}
