// A page of a PixelPageRoute stands on the app's ground: the page under it never shows through as one comes or goes.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  testWidgets('a page takes its ground with it under a finger', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      PixelApp(navigatorKey: navigator, home: const Text('The list')),
    );
    navigator.currentState!
        .push(PixelPageRoute<void>(builder: (_) => const Text('The task')))
        .ignore();
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(const Offset(4, 420));
    await finger.moveBy(const Offset(40, 0));
    await finger.moveBy(const Offset(160, 0));
    await tester.pump();
    final ground = PixelTheme.of(tester.element(find.text('The task')))
        .colors
        .background;
    final grounds = [
      for (final box
          in find
              .ancestor(
                of: find.text('The task'),
                matching: find.byType(ColoredBox),
              )
              .evaluate())
        if ((box.widget as ColoredBox).color == ground)
          (box.renderObject! as RenderBox).localToGlobal(Offset.zero).dx,
    ];
    expect(grounds, contains(moreOrLessEquals(200)));
    await finger.up();
    await tester.pumpAndSettle();
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
