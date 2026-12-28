import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  for (final size in const [Size(390, 844), Size(1440, 900)]) {
    testWidgets('a toast hugs its words, in the middle of the page, at '
        '${size.width.round()}', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const FrostedApp(
          debugShowCheckedModeBanner: false,
          brightness: Brightness.light,
          home: SizedBox(key: ValueKey('page')),
        ),
      );
      Future<Rect> shown(String words) async {
        FrostedToast.show(
          tester.element(find.byKey(const ValueKey('page'))),
          Text(words),
          actionLabel: const Text('Undo'),
          onAction: () {},
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        return tester.getRect(find.byType(FrostedSnackBar));
      }

      final short = await shown('Saved');
      expect(short.width, lessThan(240));
      expect(short.center.dx, moreOrLessEquals(size.width / 2, epsilon: 1));
      // No hole between its words and its action.
      expect(
        tester.getRect(find.text('Undo')).left -
            tester.getRect(find.text('Saved')).right,
        lessThan(40),
      );
      final long = await shown(
        'The guide went to the printer with all of its twenty-four pages and '
        'the foldout map, and a copy to the Trust',
      );
      expect(long.width, moreOrLessEquals(size.width < 600 ? 358 : 440));
      expect(long.center.dx, moreOrLessEquals(size.width / 2, epsilon: 1));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 12));
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
