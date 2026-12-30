// What a control draws at its edge has the control's own corners: the line of the
// keyboard, an error's, the colour under a pointer and under a finger.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

void main() {
  for (final MapEntry(key: name, value: part) in everyPart.entries) {
    testWidgets(name, (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(700, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        HyperApp(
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
