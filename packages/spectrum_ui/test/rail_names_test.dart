// A column of icons says the name of a place to a pointer and to the keys.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'every_part.dart' show places;

void main() {
  for (final shell in [true, false]) {
    testWidgets(shell ? 'in a scaffold' : 'on its own', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        SpectrumApp(
          home: shell
              ? SpectrumScaffold(
                  destinations: places,
                  selectedIndex: 0,
                  onDestinationSelected: (_) {},
                  body: const SizedBox(),
                )
              : Row(
                  children: [
                    SpectrumSideNavigation(
                      isCollapsed: true,
                      destinations: places,
                      selectedIndex: 0,
                      onDestinationSelected: (_) {},
                    ),
                  ],
                ),
        ),
      );
      expect(find.text('Projects'), findsNothing);
      final hand = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await hand.addPointer(location: const Offset(700, 500));
      final folder = find.byWidgetPredicate(
        (w) => w is SpectrumIcon && w.icon == SpectrumIcons.folder,
      );
      await hand.moveTo(tester.getCenter(folder));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('Projects'), findsOneWidget);
      expect(
        tester.getCenter(find.text('Projects')).dx,
        greaterThan(tester.getCenter(folder).dx),
      );
      await hand.moveTo(const Offset(700, 500));
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      expect(find.text('Projects'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
    });
  }
}
