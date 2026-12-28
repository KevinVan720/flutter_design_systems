import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_parts.dart';

/// A toast is as wide as its words, in the middle, and its action has their size.
void main() {
  Future<Rect> shown(WidgetTester tester, String words, double width) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext page;
    await tester.pumpWidget(
      ApplianceApp(
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    showApplianceToast(page, words, actionLabel: 'Undo', onAction: () {});
    await tester.pumpAndSettle();
    return tester.getRect(
      find
          .ancestor(
            of: find.text(words),
            matching: find.byType(ApplianceSurface),
          )
          .first,
    );
  }

  for (final width in [402.0, 1440.0]) {
    testWidgets('a few words make a small toast at $width', (tester) async {
      final toast = await shown(tester, 'Moved', width);
      expect(toast.width, lessThan(260));
      expect(toast.center.dx, closeTo(width / 2, .6));
      // Nothing is left over between the words and what answers them.
      expect(
        tester.getRect(find.text('Undo')).left -
            tester.getRect(find.text('Moved')).right,
        lessThan(40),
      );
      double size(String words) =>
          tester.widget<Text>(find.text(words)).style!.fontSize!;
      expect(size('Undo'), size('Moved'));
      await tester.pumpAndSettle(const Duration(seconds: 11));
    });

    testWidgets('many wrap at its most, at $width', (tester) async {
      // The glass, a frame of 4 round it.
      final toast = await shown(tester, 'All of it is here. ' * 8, width);
      expect(toast.width, closeTo(width == 402 ? 362 : 432, 1));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle(const Duration(seconds: 11));
    });
  }
}
