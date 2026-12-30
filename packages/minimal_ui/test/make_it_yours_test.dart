// The two examples of make_it_yours.dart do what they say: the theme's
// (brand) lays its corners, density, lines, cards, dividers and part sizes over any theme,
// colours kept; the part's (saveButton) draws one button in its own fill
// and room.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'make_it_yours.dart';

void main() {
  test('brand changes the theme, colours kept', () {
    for (final b in Brightness.values) {
      final own = MinimalThemeData.standard(b);
      final t = brand(own);
      expect(t.colors, own.colors);
      expect(t.shapeScheme.corners.small, 10);
      expect(t.density, MinimalDensity.comfortable);
      expect(t.hairline, .5);
      expect(t.cardTreatment, MinimalCardTreatment.flat);
      expect(t.dividers.indent, const EdgeInsetsDirectional.only(start: 52));
      expect(
        t.components.primaryButton?.fixedSize?.resolve({}),
        const Size.fromHeight(40),
      );
      expect(
        t.components.checkbox?.fixedSize?.resolve({}),
        const Size.square(20),
      );
    }
  });

  testWidgets('brand sizes the primary button and the checkbox', (
    tester,
  ) async {
    await tester.pumpWidget(
      MinimalApp(
        customize: brand,
        brightness: Brightness.light,
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MinimalButton(onPressed: () {}, child: const Text('Go')),
              MinimalCheckbox(value: true, onChanged: (_) {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(MinimalButton)).height,
      greaterThanOrEqualTo(40),
    );
    final face = find.descendant(
      of: find.byType(MinimalCheckbox),
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_CheckFace',
      ),
    );
    expect(tester.getSize(face), const Size.square(20));
  });

  testWidgets('saveButton draws its own fill and room', (tester) async {
    var saved = 0;
    await tester.pumpWidget(
      MinimalApp(
        brightness: Brightness.light,
        home: Center(child: saveButton(() => saved++)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    expect(saved, 1);
    final face = find
        .descendant(
          of: find.byType(MinimalButton),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == 'MinimalAnimatedBox',
          ),
        )
        .first;
    final decoration = (tester.widget(face) as dynamic).decoration;
    expect((decoration as dynamic).color, const Color(0xFF0F766E));
    // Its own room: the words stand 20 in from the face's start.
    expect(
      tester.getTopLeft(find.text('Save')).dx - tester.getTopLeft(face).dx,
      20,
    );
  });
}
