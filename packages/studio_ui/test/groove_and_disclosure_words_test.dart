// A groove is cut its whole length, and a disclosure whose title holds more than words still says them.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  testWidgets('a groove is cut from end to end', (tester) async {
    await tester.pumpWidget(
      const StudioApp(
        home: Center(child: SizedBox(width: 240, child: StudioGroove())),
      ),
    );
    final lines = find.descendant(
      of: find.byType(StudioGroove),
      matching: find.byType(ColoredBox),
    );
    expect(lines, findsNWidgets(2));
    for (final line in lines.evaluate()) {
      expect(line.size, const Size(240, 1));
    }
  });

  testWidgets('a title of a mark and words is heard', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const StudioApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: StudioDisclosure(
            title: Row(
              children: [
                StudioWorkMark(state: RawWorkState.done, semanticLabel: ''),
                Flexible(child: Text('Read 75 words')),
              ],
            ),
            child: Text('The brief for the workshops'),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Read 75 words')),
      isSemantics(
        label: 'Read 75 words',
        isButton: true,
        hasTapAction: true,
        hasExpandedState: true,
      ),
    );
    semantics.dispose();
  });
}
