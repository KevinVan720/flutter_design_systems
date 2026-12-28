import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

WeFace _faceOf(WidgetTester tester, Finder part) => tester
    .widget<WeSurface>(
      find.descendant(of: part, matching: find.byType(WeSurface)).first,
    )
    .face;

void main() {
  testWidgets('a dialog has its words in the middle and its answers side by '
      'side at its foot', (tester) async {
    await show(
      tester,
      WeDialog(
        title: const Text('Leave?'),
        content: const Text('Your changes go.'),
        actions: [
          WeButton(onPressed: () {}, child: const Text('Cancel')),
          WeButton.primary(onPressed: () {}, child: const Text('Leave')),
        ],
      ),
    );
    final dialog = tester.getRect(find.byType(WeDialog));
    expect(dialog.width, 320);
    for (final words in ['Leave?', 'Your changes go.']) {
      expect(
        tester.getRect(find.text(words)).center.dx,
        closeTo(dialog.center.dx, 1),
      );
    }
    final cells = [
      for (final button in find.byType(WeButton).evaluate())
        tester.getRect(find.byWidget(button.widget)),
    ];
    expect(cells.first.left, closeTo(dialog.left, 0.5));
    expect(cells.last.right, closeTo(dialog.right, 0.5));
    expect(cells.first.width, closeTo(cells.last.width, 0.5));
    for (final cell in cells) {
      expect((cell.height, cell.bottom), (64, dialog.bottom));
    }
    // The main one is a green word, not a green block.
    final main = find.byType(WeButton).last;
    expect(_faceOf(tester, main).fill.a, 0);
    expect(
      DefaultTextStyle.of(
        tester.element(find.descendant(of: main, matching: find.text('Leave'))),
      ).style.color,
      WeColors.dark.link,
    );
  });

  testWidgets('long answers stand under one another', (tester) async {
    await show(
      tester,
      WeDialog(
        title: const Text('Leave without saving?'),
        actions: [
          for (final name in [
            'Go on with this page',
            'Leave without saving it',
          ])
            WeButton(onPressed: () {}, child: Text(name)),
        ],
      ),
    );
    final first = tester.getRect(find.byType(WeButton).first);
    final last = tester.getRect(find.byType(WeButton).last);
    expect(first.width, closeTo(320, 0.5));
    // The main one stands on top.
    expect(first.top, greaterThanOrEqualTo(last.bottom - 0.5));
  });

  testWidgets('a field with a ground of its own keeps it in a dialog', (
    tester,
  ) async {
    const own = Color(0xFF102030);
    await show(
      tester,
      const WeDialog(
        title: Text('New project'),
        content: WeTextField(
          style: WeStyle(backgroundColor: WidgetStatePropertyAll(own)),
        ),
      ),
    );
    expect(_faceOf(tester, find.byType(WeTextField)).fill, own);
  });
}
