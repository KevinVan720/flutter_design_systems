// What a pointer and a press bring on the header of a disclosure keeps to the cut
// corners of its panel: by itself, in an accordion, shut and open.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final open in const [false, true]) {
    testWidgets('a header ${open ? 'over its words' : 'that is shut'}', (
      tester,
    ) async {
      await tester.pumpWidget(
        CyberdeckApp(
          debugShowCheckedModeBanner: false,
          home: Center(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  CyberdeckDisclosure(
                    title: const Text('Pickup'),
                    initiallyExpanded: open,
                    child: const Text('At the desk'),
                  ),
                  CyberdeckAccordion<int>(
                    initiallyExpanded: {if (open) 1},
                    children: const [
                      CyberdeckDisclosure(
                        value: 0,
                        title: Text('Delivery'),
                        child: Text('Two days'),
                      ),
                      CyberdeckDisclosure(
                        value: 1,
                        title: Text('Payment'),
                        child: Text('By card'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        await tester.runDesignCheck(const DesignEdgeShapeCheck()),
        hasNoDesignProblems,
      );
    });
  }
}
