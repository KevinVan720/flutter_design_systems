// What someone who asks the system for more contrast sees beside the words.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_ui/hyper_ui.dart';
import 'package:hyper_ui/src/face/surface.dart';
import 'package:hyper_ui/src/parts/choices.dart' show HyperKnob;

import 'support.dart';

final _themes = [HyperThemeData.light(), HyperThemeData.dark()];

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  testWidgets('a knob stands out from its filling', (tester) async {
    for (final theme in _themes) {
      await show(
        tester,
        HyperSlider(value: 0.5, onChanged: (_) {}),
        theme: theme,
        strong: true,
        width: 320,
      );
      final picture = await seen(tester);
      final knob = tester.getRect(find.byType(HyperKnob));
      final filling = Offset(
        tester.getRect(find.byType(HyperSlider)).left + 40,
        knob.center.dy,
      );
      expect(
        _contrast(
          colorAt(tester, picture, knob.center),
          colorAt(tester, picture, filling),
        ),
        greaterThan(3),
        reason: theme.colors.brightness.name,
      );
    }
    await clear(tester);
  });

  testWidgets('a long list has an outline, and none else', (tester) async {
    for (final strong in [false, true]) {
      await show(
        tester,
        SizedBox(
          height: 300,
          child: CustomScrollView(
            slivers: [
              HyperSliverListGroup(
                itemCount: 3,
                itemBuilder: (context, index) =>
                    HyperListTile(title: Text('Row $index')),
              ),
            ],
          ),
        ),
        strong: strong,
        width: 320,
      );
      final list = tester.widget<DecoratedSliver>(find.byType(DecoratedSliver));
      expect(
        (list.decoration as BoxDecoration).border,
        strong ? isNotNull : isNull,
      );
    }
    await clear(tester);
  });

  testWidgets('the bar at the foot has an outline, and none else', (
    tester,
  ) async {
    for (final strong in [false, true]) {
      await show(
        tester,
        HyperNavigationBar(
          destinations: const [
            HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
            HyperDestination(icon: HyperIcon(HyperIcons.search), label: 'Find'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
        strong: strong,
      );
      final bar = tester.widget<HyperSurface>(
        find
            .descendant(
              of: find.byType(HyperNavigationBar),
              matching: find.byType(HyperSurface),
            )
            .first,
      );
      expect(bar.face.edgeWidth, strong ? 1 : 0);
    }
    await clear(tester);
  });
}
