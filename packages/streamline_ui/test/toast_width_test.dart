import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a toast hugs its words up to its greatest width', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(900, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const SizedBox(key: ValueKey('page'))));
    Future<Rect> shown(String words) async {
      showStreamlineToast(
        tester.element(find.byKey(const ValueKey('page'))),
        Text(words),
        actionLabel: const Text('Undo'),
        onAction: () {},
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final close = tester.getRect(find.byType(StreamlineIconButton).last);
      final text = tester.getRect(find.text(words));
      return Rect.fromLTRB(text.left, text.top, close.right, text.bottom);
    }

    final short = await shown('Saved');
    expect(short.width, lessThan(260));
    // Its close key stands beside its words, and it in the middle.
    expect((short.left - 48 + short.right + 8) / 2, closeTo(450, 1));
    final long = await shown(
      'The guide went to the printer with all of its twenty-four pages and the '
      'foldout map, and a copy to the Trust',
    );
    expect(long.width, inInclusiveRange(360, 440));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 12));
    await tester.pump(const Duration(seconds: 1));
  });
}
