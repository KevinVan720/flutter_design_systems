// A rail is as wide as the longest word of its names, so that none is broken: in
// Spanish "Proyectos" was, and at large text "Projects" and "Settings" too.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('no name on a rail is broken inside a word, at $scale', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(834, 1112);
      addTearDown(tester.view.reset);
      await tester.runAsync(neumorphicLoadFonts);
      const names = ['Hoy', 'Tareas', 'Proyectos', 'Ajustes', 'Horas de hoy'];
      await tester.pumpWidget(
        NeumorphicApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: Row(
                children: [
                  NeumorphicNavigationRail(
                    items: [
                      for (final name in names)
                        NeumorphicNavItem(
                          label: Text(name),
                          icon: const SizedBox.square(dimension: 20),
                        ),
                    ],
                    onDestinationSelected: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final name in names) {
        final words = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(name), matching: find.byType(RichText)),
        );
        expect(
          words.size.width,
          greaterThanOrEqualTo(words.getMinIntrinsicWidth(double.infinity)),
          reason: name,
        );
      }
      if (scale == 1) {
        expect(
          tester.getSize(find.byType(NeumorphicNavigationRail)).width,
          lessThan(110),
        );
      }
    });
  }
}
