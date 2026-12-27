// A screen reader finds what moved where it stands, not where it came from.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

/// Where a screen reader finds the control named [label], in the window.
Rect heardAt(WidgetTester tester, String label) {
  SemanticsNode? node = tester.getSemantics(find.text(label).last);
  var place = node.rect;
  while (node != null) {
    final way = node.transform;
    if (way != null) place = MatrixUtils.transformRect(way, place);
    node = node.parent;
  }
  final ratio = tester.view.devicePixelRatio;
  return Rect.fromLTRB(
    place.left / ratio,
    place.top / ratio,
    place.right / ratio,
    place.bottom / ratio,
  );
}

void main() {
  testWidgets("a menu's items, once it has grown", (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      HyperMenu(
        entries: [
          HyperMenuEntry(label: 'Mark done', onPressed: () {}),
          HyperMenuEntry(label: 'Delete', onPressed: () {}),
        ],
        builder: (context, anchor) => HyperIconButton.plain(
          icon: const HyperIcon(HyperIcons.more),
          semanticLabel: 'More',
          onPressed: anchor.toggle,
        ),
      ),
    );
    await tester.tap(find.byType(HyperIconButton));
    await wait(tester, 20);
    final words = tester.getRect(find.text('Mark done'));
    final heard = heardAt(tester, 'Mark done');
    expect(heard.contains(words.center), isTrue, reason: '$heard $words');
    expect(heard.height, greaterThanOrEqualTo(words.height));
    semantics.dispose();
    await clear(tester);
  });

  testWidgets('a page that has slid in', (tester) async {
    final semantics = tester.ensureSemantics();
    var at = 0;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SizedBox(
          width: 370,
          height: 600,
          child: HyperScaffold(
            destinations: const [
              HyperDestination(
                icon: HyperIcon(HyperIcons.home),
                label: 'Today',
              ),
              HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Time'),
            ],
            selectedIndex: at,
            onDestinationSelected: (next) => setState(() => at = next),
            body: Center(
              child: HyperButton(
                key: ValueKey(at),
                onPressed: () {},
                child: Text('Page $at'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Time'));
    await wait(tester, 20);
    final words = tester.getRect(find.text('Page 1'));
    final heard = heardAt(tester, 'Page 1');
    expect(heard.contains(words.center), isTrue, reason: '$heard $words');
    semantics.dispose();
    await clear(tester);
  });
}
