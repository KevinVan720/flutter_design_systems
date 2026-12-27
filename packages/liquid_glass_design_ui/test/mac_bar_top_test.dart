import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// With a Mac's sizes a page's bar starts at one height in every window, a low and a narrow one too: none of them is a phone, whose bar keeps 24
// points over its buttons (bar_top_test.dart).
void main() {
  Future<void> open(WidgetTester tester, Size window, Widget page) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = window;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      GlassSizes.desktop(
        child: GlassApp(debugShowCheckedModeBanner: false, home: page),
      ),
    );
    await tester.pumpAndSettle();
  }

  final bar = Align(
    alignment: Alignment.topCenter,
    child: GlassNavigationBar(
      leading: [
        GlassButtonGroup(
          items: [
            GlassBarItem(
              icon: const SizedBox.square(dimension: 20),
              semanticLabel: 'Back',
              onPressed: () {},
            ),
          ],
        ),
      ],
      title: const Text('Walks'),
      subtitle: const Text('12 this year'),
    ),
  );
  final buttons = find.byType(GlassButtonGroup);

  testWidgets(
    'with a Mac\'s sizes a bar stands in a low and a narrow window as in a high one',
    (tester) async {
      await open(tester, const Size(1000, 700), bar);
      final place = tester.getRect(buttons),
          title = tester.getRect(find.text('Walks')).top;
      for (final window in const [
        Size(1000, 560),
        Size(760, 560),
        Size(480, 700),
      ]) {
        await open(tester, window, bar);
        expect(tester.getRect(buttons), place, reason: '$window');
        expect(tester.getRect(find.text('Walks')).top, title);
      }
    },
  );

  testWidgets(
    'with a Mac\'s sizes a picture lies under the viewer\'s bar in a low window',
    (tester) async {
      final pictures = [
        for (final title in const ['Lake', 'Hills'])
          RawViewerImage.builder(
            (context) => const ColoredBox(color: Color(0xFF335577)),
            size: const Size(1200, 800),
            title: title,
          ),
      ];
      for (final window in const [Size(760, 560), Size(1000, 700)]) {
        await open(
          tester,
          window,
          Center(
            child: SizedBox(
              width: 120,
              height: 80,
              child: GlassThumbnail(images: pictures, index: 0),
            ),
          ),
        );
        await tester.tap(find.byType(GlassThumbnail));
        await tester.pumpAndSettle();
        // The large one, beside those of the strip.
        final picture = find
            .byWidgetPredicate(
              (w) => w is ColoredBox && w.color == const Color(0xFF335577),
            )
            .evaluate()
            .map((e) => e.renderObject! as RenderBox)
            .map(
              (box) => MatrixUtils.transformRect(
                box.getTransformTo(null),
                Offset.zero & box.size,
              ),
            )
            .reduce((a, b) => a.height > b.height ? a : b);
        expect(picture.height, greaterThan(300));
        expect(
          tester.getRect(find.textContaining('2')).bottom,
          lessThanOrEqualTo(picture.top),
          reason: '$window',
        );
        await tester.pumpWidget(const SizedBox());
      }
    },
  );
}
