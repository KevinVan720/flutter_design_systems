// The list of names stays inside its field's frame, and the button to the
// newest row hides whole letters, never half of one.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';

void main() {
  setUpAll(loadFaces);

  for (final direction in TextDirection.values) {
    for (final width in const [320.0, 362.0, 600.0, 1000.0]) {
      testWidgets('names under a field ${width.round()} wide, '
          '${direction.name}', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width + 40, 874);
        addTearDown(tester.view.reset);
        final comment = RawMentionsController();
        addTearDown(comment.dispose);
        await tester.pumpWidget(
          TermApp(
            home: Directionality(
              textDirection: direction,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: TermMentions(
                  triggers: const [
                    RawMentionTrigger(
                      '@',
                      label: 'People',
                      options: [
                        RawMentionOption('@Ada Moss', title: 'Ada Moss'),
                        RawMentionOption('@Ben Okafor', title: 'Ben Okafor'),
                      ],
                    ),
                  ],
                  child: TermTextField(
                    labelText: 'Comment',
                    lines: 3,
                    controller: comment,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.showKeyboard(find.byType(RawTextField));
        await tester.enterText(find.byType(RawTextField), '@');
        await tester.pumpAndSettle();
        final field = tester.getRect(find.byType(TermTextField));
        final list = tester.getRect(
          find
              .ancestor(
                of: find.text('Ada Moss'),
                matching: find.byType(TermPane),
              )
              .first,
        );
        expect(list.left, greaterThan(field.left));
        expect(list.right, lessThan(field.right));
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump(const Duration(milliseconds: 400));
      });
    }

    testWidgets('the button to the newest row, ${direction.name}', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      for (final width in const [320.0, 362.0, 401.0, 440.0]) {
        await tester.pumpWidget(
          TermApp(
            key: ValueKey(width),
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: SizedBox(
                  width: width,
                  height: 200,
                  child: TermFollowEnd(
                    controller: scroll,
                    child: ListView(
                      controller: scroll,
                      children: [
                        for (var i = 1; i < 30; i++) Text('Message $i'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView), const Offset(0, 120));
        await tester.pumpAndSettle();
        final rows = tester.getRect(find.byType(ListView));
        final button = tester.getRect(find.byType(TermButton));
        final cell = TermTheme.of(tester.element(find.byType(ListView)))
            .grid
            .cellWidth;
        final from = direction == TextDirection.ltr
            ? button.left - rows.left
            : rows.right - button.right;
        expect(
          (from / cell - (from / cell).round()).abs(),
          lessThan(.01),
          reason: '$width wide: $from from the start, a cell is $cell',
        );
      }
    });

    testWidgets('a hair less room than whole cells leaves the button at the '
        'end, ${direction.name}', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Future<(Rect, Rect, double)> at(double width) async {
        await tester.pumpWidget(
          TermApp(
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: SizedBox(
                  width: width,
                  height: 200,
                  child: TermFollowEnd(
                    controller: scroll,
                    alignment: AlignmentDirectional.bottomEnd,
                    child: ListView(
                      controller: scroll,
                      children: [
                        for (var i = 1; i < 30; i++) Text('Message $i'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView), const Offset(0, 120));
        await tester.pumpAndSettle();
        final list = find.byType(ListView);
        return (
          tester.getRect(list),
          tester.getRect(find.byType(TermButton)),
          TermTheme.of(tester.element(list)).grid.cellWidth,
        );
      }

      // Widths of words carry a hair on some systems.
      final (_, button, cell) = await at(320);
      final (rows, end, _) = await at(button.width + 20 * cell - .001);
      expect(
        direction == TextDirection.ltr
            ? rows.right - end.right
            : end.left - rows.left,
        moreOrLessEquals(0, epsilon: .01),
      );
    });
  }
}
