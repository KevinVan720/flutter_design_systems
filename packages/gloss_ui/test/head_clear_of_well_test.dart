// The head of a disclosure in a group lies in the group's well. Its plate under the pointer stands clear of the well's
// edge above, below and beside it: it reached the top and covered the well's line there.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_parts.dart';

void main() {
  testWidgets("a head's plate stands clear of its well", (tester) async {
    await tester.pumpWidget(
      const GlossApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: GlossDisclosureGroup(
              children: [
                GlossDisclosure(
                  title: Text('Delivery'),
                  child: Text('Two days'),
                ),
                GlossDisclosure(title: Text('Returns'), child: Text('A month')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final well = tester.getRect(find.byType(GlossDisclosureGroup));
    final heads = find.byType(GlossDisclosure);
    Rect plate(int i) => tester.getRect(
      find
          .descendant(
            of: heads.at(i),
            matching: find.byType(AnimatedGlossSurface),
          )
          .first,
    );
    expect(plate(0).top - well.top, greaterThanOrEqualTo(4));
    expect(well.bottom - plate(1).bottom, greaterThanOrEqualTo(4));
    // The head is as tall as before, for a finger too.
    final theme = GlossTheme.of(tester.element(heads.first));
    expect(
      tester.getSize(heads.first).height,
      greaterThanOrEqualTo(theme.controlHeight + 4),
    );
  });
}
