// A screen has one burst; any other draws as a flat stamp. A change of width builds the page's other layout, and with it
// a new burst: it has the place the old one leaves, by itself.
import 'package:comic_ui/comic_parts.dart' show ComicBurstLedger;
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const _burst = ComicBurst(number: '23', over: 'In', under: 'days!');

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadComicFonts();
  });

  void size(WidgetTester tester, double width) {
    tester.view.physicalSize = Size(width, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // The page's first burst, then a frame for one that had to wait.
  Future<void> change(WidgetTester tester, double width) async {
    size(tester, width);
    await tester.pump();
    await tester.pump();
  }

  Widget page(Widget child) =>
      comicApp(ComicBurstLedger(child: SingleChildScrollView(child: child)));

  for (final (narrow, wide) in const [(402.0, 1440.0), (834.0, 1024.0)]) {
    testWidgets('a splash keeps its burst from ${narrow.toInt()} to '
        '${wide.toInt()} wide and back', (tester) async {
      size(tester, narrow);
      await tester.pumpWidget(
        page(
          const ComicSplash(
            title: 'The long weekend',
            compact: true,
            burst: ComicCoverBurst('23', over: 'In', under: 'days!'),
          ),
        ),
      );
      expect(find.byType(ComicStamp), findsNothing);
      for (final width in [wide, narrow, wide]) {
        await change(tester, width);
        expect(find.byType(ComicBurst), findsOneWidget);
        expect(find.byType(ComicStamp), findsNothing, reason: 'at $width');
      }
    });

    testWidgets('a burst built before the old one has left takes its place in '
        'the next frame, ${narrow.toInt()} to ${wide.toInt()} and back', (
      tester,
    ) async {
      size(tester, narrow);
      await tester.pumpWidget(
        page(
          Builder(
            builder: (context) {
              final desk = ComicTheme.of(context).desk;
              const none = SizedBox();
              // Above the page's words on a desktop, under them on a phone.
              return Column(
                children: [
                  desk ? _burst : none,
                  const Text('Words'),
                  desk ? none : _burst,
                ],
              );
            },
          ),
        ),
      );
      expect(find.byType(ComicStamp), findsNothing);
      for (final width in [wide, narrow, wide]) {
        await change(tester, width);
        expect(find.byType(ComicBurst), findsOneWidget);
        expect(find.byType(ComicStamp), findsNothing, reason: 'at $width');
      }
    });
  }

  testWidgets('of two bursts one is a stamp, until the other goes', (
    tester,
  ) async {
    size(tester, 402);
    Widget two({required bool both}) => page(
      Column(
        children: [
          if (both) const ComicBurst(key: ValueKey('first'), number: '1'),
          const ComicBurst(key: ValueKey('second'), number: '2'),
        ],
      ),
    );
    Finder stampIn(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(ComicStamp),
    );
    await tester.pumpWidget(two(both: true));
    expect(stampIn('first'), findsNothing);
    expect(stampIn('second'), findsOneWidget);
    await tester.pumpWidget(two(both: false));
    await tester.pump();
    expect(stampIn('second'), findsNothing);
  });
}
