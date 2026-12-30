// What stands in a row has the same room on both sides, and words beside each other
// in a bar one line.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/src/parts/row_face.dart' show WeRowArrow;
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  setUpAll(weLoadFonts);

  for (final direction in TextDirection.values) {
    testWidgets(
      'the arrows between crumbs stand in the middle, however short a word is, ${direction.name}',
      (tester) async {
        await tester.pumpWidget(
          WeApp(
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: WeBreadcrumb(
                  crumbs: [
                    WeCrumb(label: 'Files', onPressed: () {}),
                    WeCrumb(label: 'Field guides', onPressed: () {}),
                    WeCrumb(label: 'A', onPressed: () {}),
                    const WeCrumb(label: 'Drafts'),
                  ],
                ),
              ),
            ),
          ),
        );
        final words = [
          for (final word in ['Files', 'Field guides', 'A', 'Drafts'])
            tester.getRect(find.text(word)),
        ]..sort((a, b) => a.left.compareTo(b.left));
        final arrows = [
          for (var i = 0; i < 3; i++)
            tester.getRect(find.byType(WeRowArrow).at(i)),
        ]..sort((a, b) => a.left.compareTo(b.left));
        for (final (i, arrow) in arrows.indexed) {
          expect(
            arrow.left - words[i].right,
            closeTo(words[i + 1].left - arrow.right, .5),
            reason: 'arrow $i',
          );
        }
      },
    );
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'a button in a bar has its words on the title\'s line, text $scale',
      (tester) async {
        await tester.pumpWidget(
          WeApp(
            builder: (context, page) => MediaQuery.withClampedTextScaling(
              minScaleFactor: scale,
              maxScaleFactor: scale,
              child: page!,
            ),
            home: Align(
              alignment: Alignment.topCenter,
              child: WeAppBar(
                title: const Text('Notes'),
                actions: [
                  WeButton.text(onPressed: () {}, child: const Text('Save')),
                ],
              ),
            ),
          ),
        );
        double line(String word) {
          final words = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(word),
              matching: find.byType(RichText),
            ),
          );
          return words.localToGlobal(Offset.zero).dy +
              words.getDryBaseline(words.constraints, TextBaseline.alphabetic)!;
        }

        expect(line('Save'), closeTo(line('Notes'), .5));
      },
    );
  }
}
