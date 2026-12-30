// The rim, the shade and the focus's light of a part have the shape its style
// gives it.
import 'package:gloss_ui/gloss_ui.dart';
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
  ]) {
    testWidgets('a $name part has one shape, rim and light too', (
      tester,
    ) async {
      final style = GlossStyle.from(shape: shape);
      await tester.pumpWidget(
        GlossApp(
          debugShowCheckedModeBanner: false,
          theme: GlossThemeData.light().copyWith(
            disclosureGroupStyle: style,
            tabBarStyle: style,
            buttonStyle: style,
          ),
          home: Center(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  const GlossDisclosureGroup(
                    children: [
                      GlossDisclosure(
                        title: Text('Delivery'),
                        child: Text('Two days'),
                      ),
                    ],
                  ),
                  GlossTabBar(
                    tabs: const [Text('All'), Text('Mine')],
                    selectedIndex: 0,
                    onTap: (_) {},
                  ),
                  GlossButton(onPressed: () {}, child: const Text('Save')),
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
