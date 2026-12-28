// The current place of a rail is marked as Carbon's side navigation marks it: on
// the selected ground, with a rule at its start, right to left too.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('the current place of a rail, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        CarbonApp(
          debugShowCheckedModeBanner: false,
          brightness: Brightness.light,
          home: Directionality(
            textDirection: direction,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: RepaintBoundary(
                key: const Key('rail'),
                child: CarbonNavigationRail(
                  destinations: const [
                    CarbonDestination(
                      icon: SizedBox.square(dimension: 9),
                      label: 'Today',
                    ),
                    CarbonDestination(
                      icon: SizedBox.square(dimension: 9),
                      label: 'Tasks',
                    ),
                  ],
                  selectedIndex: 1,
                  onDestinationSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final colors = CarbonTheme.of(tester.element(find.text('Tasks'))).colors;
      final box = tester.getRect(find.byKey(const Key('rail')));
      final image = (await tester.runAsync(() async {
        final picture = await tester
            .renderObject<RenderRepaintBoundary>(find.byKey(const Key('rail')))
            .toImage();
        final bytes = await picture.toByteData();
        final width = picture.width;
        picture.dispose();
        return (bytes!, width);
      }))!;
      Color at(double x, double y) {
        final (bytes, width) = image;
        final i = (y.floor() * width + x.floor()) * 4;
        return Color.fromARGB(
          bytes.getUint8(i + 3),
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
      }

      final place = tester
          .getRect(find.text('Tasks'))
          .shift(-box.topLeft);
      final y = place.center.dy;
      final ground = direction == TextDirection.ltr
          ? place.left - 4
          : place.right + 4;
      expect(
        at(ground, y).toARGB32(),
        Color.alphaBlend(
          colors.backgroundSelected,
          colors.background,
        ).toARGB32(),
        reason: 'its ground',
      );
      final across = [for (var x = 0.0; x < box.width; x++) at(x, y)];
      final rule = [
        for (final (x, color) in across.indexed)
          if (color == colors.interactive) x,
      ];
      // The rail has a line of 1 at its end.
      final from = direction == TextDirection.ltr ? 0 : box.width.round() - 3;
      expect(rule, [from, from + 1, from + 2], reason: 'the rule at its start');
    });
  }
}
