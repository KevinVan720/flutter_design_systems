import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

// A toast is as wide as what it says, up to the toaster's most, and stands in the
// middle of the window.
void main() {
  testWidgets('a toast hugs its words and its action', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 600);
    addTearDown(tester.view.reset);
    await tester.runAsync(pixelLoadFonts);
    late BuildContext page;
    await tester.pumpWidget(
      PixelApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );

    Future<Rect> shows(String words) async {
      final toast = showPixelToast(
        page,
        Text(words),
        actionLabel: const Text('Undo'),
        onAction: () {},
      );
      await tester.pumpAndSettle();
      final box = tester.getRect(
        find
            .ancestor(of: find.text(words), matching: find.byType(PixelPaint))
            .first,
      );
      final said = tester.getRect(find.text(words));
      final undo = tester.getRect(find.widgetWithText(PixelButton, 'Undo'));
      expect(undo.left - said.right, lessThan(16), reason: words);
      expect(box.center.dx, closeTo(500, 2), reason: words);
      toast.dismiss();
      await tester.pumpAndSettle();
      return box;
    }

    final short = await shows('Saved');
    final long = await shows('The new names stay');
    expect(short.width, lessThan(long.width - 40));

    // What it says goes on in a second line at the toaster's most.
    final most = await shows('A notice that has much to say ' * 4);
    expect(most.width, lessThanOrEqualTo(440));
  });
}
