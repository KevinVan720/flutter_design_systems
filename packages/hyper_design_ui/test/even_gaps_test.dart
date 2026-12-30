// What stands in a row has the same room on both sides, and people in a group are told apart whatever colours they have.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

void main() {
  setUpAll(hyperLoadFonts);

  for (final direction in TextDirection.values) {
    testWidgets(
      'the arrows between crumbs stand in the middle, however short a word is, ${direction.name}',
      (tester) async {
        await tester.pumpWidget(
          HyperApp(
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: HyperBreadcrumb(
                  crumbs: [
                    HyperCrumb(label: 'Files', onPressed: () {}),
                    HyperCrumb(label: 'Field guides', onPressed: () {}),
                    HyperCrumb(label: 'A', onPressed: () {}),
                    const HyperCrumb(label: 'Drafts'),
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
            tester.getRect(find.byType(HyperIcon).at(i)),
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

    testWidgets('two people of one colour are two circles, ${direction.name}', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 600);
      addTearDown(tester.view.reset);
      const face = HyperStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0xFFCC0000)),
      );
      await tester.pumpWidget(
        HyperApp(
          home: Directionality(
            textDirection: direction,
            child: const Center(
              child: HyperAvatarGroup(
                children: [
                  HyperAvatar(initials: 'A', size: 36, style: face),
                  HyperAvatar(initials: 'B', size: 36, style: face),
                ],
              ),
            ),
          ),
        ),
      );
      final first = tester.getRect(find.byType(HyperAvatar).at(1)),
          second = tester.getRect(find.byType(HyperAvatar).at(0));
      final one = first.left < second.left == (direction == TextDirection.ltr)
          ? first
          : second;
      final picture = await seen(tester),
          page = colorAt(tester, picture, one.topLeft - const Offset(20, 20)),
          out = direction == TextDirection.ltr ? 1 : -1;
      expect(
        near(
          colorAt(
            tester,
            picture,
            one.center + Offset(out * (one.width / 2 + 1), 0),
          ),
          page,
          .1,
        ),
        isTrue,
        reason: 'the page shows between them',
      );
    });
  }
}
