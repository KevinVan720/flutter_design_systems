// What a control draws at its edge has the control's own corners: the line of the
// keyboard, an error's, the colour under a pointer and under a finger.
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

// The check compares a day's line with the block behind the span, and doesn't
// read that a group cuts what its rows draw to its corners.
const _others = {'range calendar', 'ranges with a name', 'a form with a fault'};

void main() {
  for (final MapEntry(key: name, value: part) in everyPart.entries.where(
    (entry) => !_others.contains(entry.key),
  )) {
    testWidgets(name, (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(700, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WeApp(
          debugShowCheckedModeBanner: false,
          home: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: part(),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        await tester.runDesignCheck(const DesignEdgeShapeCheck()),
        hasNoDesignProblems,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    });
  }
}
