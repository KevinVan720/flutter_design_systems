// A board's card shows that the keyboard is on it: its line is drawn round in the
// ink of the focus.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets("a card's focus is seen, ${brightness.name}", (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        SketchApp(
          home: Center(
            child: SizedBox(
              width: 300,
              height: 360,
              child: SketchBoard<String>(
                columns: const [
                  RawBoardColumn(
                    id: 'todo',
                    label: 'To do',
                    items: ['Write the text', 'Book a room'],
                  ),
                ],
                labelOf: (item) => item,
                onMove: (_) {},
                itemBuilder: (context, item) => Text(item),
              ),
            ),
          ),
        ),
      );
      expect(
        await tester.runDesignCheck(const DesignFocusMarkCheck()),
        hasNoDesignProblems,
      );
    });
  }
}
