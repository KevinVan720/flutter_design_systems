// What is a tile with a corner of its own, an avatar, a count, a palette's
// swatch, has no rounder one than the theme's.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCornerScale, RawShapeScheme;

import 'palette_fixtures.dart';

/// Every step [radius].
KeycapThemeData _all(double radius) =>
    KeycapThemeData.of(Brightness.light).copyWith(
      shapeScheme: RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: radius,
          small: radius,
          medium: radius,
          large: radius,
          extraLarge: radius,
        ),
      ),
    );

/// The radii of every box decoration in [part].
Set<double> _drawn(WidgetTester tester, Finder part) => {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: part, matching: find.byType(DecoratedBox)),
  ))
    if (box.decoration case BoxDecoration(:final BorderRadius borderRadius))
      borderRadius.topLeft.x,
};

void main() {
  for (final (name, most, part) in <(String, double, Widget)>[
    ('an avatar', 10, const KeycapAvatar(name: 'Noa Ferreira', size: 40)),
    ('a count', 6, const KeycapBadge(count: 12)),
    ('a palette swatch', 6, KeycapPaletteSwatch(testPalettes.first, size: 24)),
  ]) {
    testWidgets("$name is no rounder than the theme's corners", (tester) async {
      Future<Set<double>> at(KeycapThemeData theme) async {
        await tester.pumpWidget(
          KeycapApp(
            theme: theme,
            home: Center(child: part),
          ),
        );
        await tester.pumpAndSettle();
        return _drawn(tester, find.byWidget(part));
      }

      expect(await at(KeycapThemeData.of(Brightness.light)), contains(most));
      expect(await at(_all(3)), everyElement(lessThanOrEqualTo(3)));
      expect(await at(_all(0)), everyElement(0));
      expect(await at(_all(20)), contains(most));
    });
  }
}
