// A style's shape is that of the whole control, a bank of cells or a button in two
// halves, and what a pointer and the focus bring follows it.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final (name, shape) in const [
    ('square', RoundedRectangleBorder()),
    (
      'rounded',
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    (
      'cut',
      BeveledRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
  ]) {
    testWidgets('a control of parts has a $name shape as a whole', (
      tester,
    ) async {
      final style = NeumorphicStyle.from(shape: shape);
      await tester.pumpWidget(
        NeumorphicApp(
          debugShowCheckedModeBanner: false,
          theme: NeumorphicThemeData.light().copyWith(
            segmentedButtonStyle: style,
            filledButtonStyle: style,
          ),
          home: Center(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  NeumorphicToggleGroup<int>(
                    semanticLabel: 'Style',
                    items: const [
                      NeumorphicButtonSegment(0, label: Text('Bold')),
                      NeumorphicButtonSegment(1, label: Text('Thin')),
                    ],
                    selected: const {0},
                    onChanged: (_) {},
                  ),
                  NeumorphicSegmentedButton<int>(
                    semanticLabel: 'Span',
                    segments: const [
                      NeumorphicButtonSegment(0, label: Text('Day')),
                      NeumorphicButtonSegment(1, label: Text('Week')),
                    ],
                    value: 0,
                    onChanged: (_) {},
                  ),
                  NeumorphicTabBar(
                    tabs: const [Text('All'), Text('Mine')],
                    onChanged: (_) {},
                  ),
                  NeumorphicSplitButton(
                    label: const Text('Save'),
                    onPressed: () {},
                    actions: [
                      NeumorphicSplitAction(
                        label: const Text('Save a copy'),
                        onPressed: () {},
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
