import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui/src/face/light.dart';

import 'support.dart';

void main() {
  testWidgets('with less motion a light stands still under a held place', (
    tester,
  ) async {
    await show(
      tester,
      HyperNavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        destinations: const [
          HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
          HyperDestination(icon: HyperIcon(HyperIcons.search), label: 'Find'),
          HyperDestination(
            icon: HyperIcon(HyperIcons.settings),
            label: 'Setup',
          ),
        ],
      ),
      width: 370,
      still: true,
    );
    final light = HyperLightScope.maybeOf(tester.element(find.text('Find')))!
        .light;
    expect(light.strength, 0);

    final place = tester.getCenter(find.text('Find'));
    final finger = await tester.startGesture(place);
    // A press is one after a moment: until then it may be a scroll.
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    expect(light.strength, 1);
    expect(light.at, place);

    await finger.moveBy(const Offset(6, 3));
    await tester.pump();
    expect(light.at, place, reason: 'it stands still');

    await finger.up();
    await tester.pump();
    await tester.pump();
    expect(light.strength, 0);

    // The bar goes while a finger holds it.
    final other = await tester.startGesture(place);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    expect(light.strength, 1);
    await clear(tester);
    await other.up();
  });
}
