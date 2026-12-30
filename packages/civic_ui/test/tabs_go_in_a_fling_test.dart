import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_ui.dart';

/// Tabs may go while the strip they are in still runs.
void main() {
  for (final left in [1, 2]) {
    testWidgets('all tabs but $left go in the middle of a fling', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 400);
      addTearDown(tester.view.reset);
      Future<void> show(int many) => tester.pumpWidget(
        CivicApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: CivicTabBar(
                tabs: [
                  for (var i = 0; i < many; i++)
                    CivicTab(label: Text('Section $i')),
                ],
                selectedIndex: 0,
                onTap: (_) {},
              ),
            ),
          ),
        ),
      );
      final more = find.byKey(const ValueKey<String>('civic-tabs-after'));
      await show(12);
      await tester.pumpAndSettle();
      expect(more, findsWidgets);
      await tester.fling(
        find.byType(Scrollable).first,
        const Offset(-60, 0),
        250,
      );
      await tester.pump(const Duration(milliseconds: 16));
      await show(left);
      expect(tester.takeException(), isNull);
      // What says that there is more goes with them.
      await tester.pumpAndSettle();
      expect(more, findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));
  }
}
