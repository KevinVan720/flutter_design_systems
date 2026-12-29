// An app that makes the corners rounder in one value (`corners.scaled(1.6)`) raises the cap of a pill's ends too. A pill
// of one line is round to its middle already: its badge, chip or tag stays as big as it was. They reserved room for
// ends of the cap's radius, so a "3" stood in a bead of 42 and the rows that held one were higher than the others.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadNeumorphicFonts);

  final parts = <String, Widget>{
    'a badge': const NeumorphicBadge(3),
    'a badge past its most': const NeumorphicBadge(120),
    'a chip': NeumorphicChip(label: const Text('Design'), onPressed: () {}),
    'a chip one can remove': NeumorphicChip(
      label: const Text('Design'),
      onDeleted: () {},
    ),
    'a tag': const NeumorphicTag(label: Text('New')),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name keeps its size', (tester) async {
      Future<Size> at(double factor) async {
        final own = NeumorphicThemeData.porcelain();
        final theme = own.copyWith(
          shapeScheme: own.shapeScheme.copyWith(
            corners: own.shapeScheme.corners.scaled(factor),
          ),
        );
        await tester.pumpWidget(
          NeumorphicApp(
            theme: theme,
            darkTheme: theme,
            home: Center(
              key: ValueKey(factor),
              child: KeyedSubtree(key: const ValueKey('part'), child: part),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.byKey(const ValueKey('part')));
      }

      final own = await at(1);
      expect(await at(1.3), own);
      expect(await at(1.6), own);
    });
  }

  testWidgets('a pill an app gives a button keeps the room its ends ask for', (
    tester,
  ) async {
    Future<double> width(double end) async {
      await tester.pumpWidget(
        NeumorphicApp(
          home: Center(
            child: NeumorphicButton(
              style: NeumorphicStyle(
                shape: WidgetStatePropertyAll(
                  NeumorphicStadiumBorder(maxRadius: end),
                ),
              ),
              onPressed: () {},
              child: const Text('Save'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(NeumorphicButton)).width;
    }

    expect(await width(40), greaterThan(await width(24)));
  });

  test('nor does the pill set in another grow', () {
    final own = NeumorphicThemeData.porcelain().shapeScheme.corners;
    EdgeInsetsGeometry room(double factor) => NeumorphicShapes.inset(
      NeumorphicShapes(own.scaled(factor)).capsule,
      4,
    ).dimensions;
    expect(room(1.6), room(1));
  });

  test('a square pill keeps no room for its ends', () {
    final own = NeumorphicThemeData.porcelain().shapeScheme.corners;
    for (final pill in [
      const NeumorphicStadiumBorder(maxRadius: 0),
      NeumorphicShapes(own.scaled(0)).capsule,
    ]) {
      expect(pill.dimensions, EdgeInsets.zero);
    }
  });
}
