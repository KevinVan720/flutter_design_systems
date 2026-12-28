// What opens at the end of a page lines up with the end of what opens it.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverAlign;

void main() {
  const key = ValueKey('key'), words = 'A choice of some words';
  Future<(Rect, Rect)> open(WidgetTester tester, RawPopoverAlign? align) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    Widget opener(BuildContext context, VoidCallback toggle, bool open) =>
        GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: const SizedBox(width: 60, height: 40),
        );
    Widget content(BuildContext context, VoidCallback close) =>
        const SizedBox(width: double.infinity, child: Text(words));
    await tester.pumpWidget(
      CarbonApp(
        home: Center(
          child: align == null
              ? CarbonPopover(width: 300, builder: opener, content: content)
              : CarbonPopover(
                  width: 300,
                  align: align,
                  builder: opener,
                  content: content,
                ),
        ),
      ),
    );
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    return (tester.getRect(find.byKey(key)), tester.getRect(find.text(words)));
  }

  // The words stand 16 or so inside their panel.
  testWidgets('a popover stands with its middle on its key', (tester) async {
    final (key, words) = await open(tester, null);
    expect(words.center.dx, moreOrLessEquals(key.center.dx, epsilon: 1));
  });

  testWidgets('or ends where its key does', (tester) async {
    final (key, words) = await open(tester, RawPopoverAlign.end);
    expect(key.right - words.right, inInclusiveRange(0, 32));
    expect(words.left, lessThan(key.left - 100));
  });

  testWidgets('or begins where it begins', (tester) async {
    final (key, words) = await open(tester, RawPopoverAlign.start);
    expect(words.left - key.left, inInclusiveRange(0, 32));
    expect(words.right, greaterThan(key.right + 100));
  });
}
