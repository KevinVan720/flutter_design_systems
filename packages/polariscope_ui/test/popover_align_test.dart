// A button at the end of a page opens what it opens over the page: it can end
// where the button does.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void _nothing() {}

void main() {
  const button = SizedBox(key: ValueKey('button'), width: 80, height: 40);

  Future<void> show(WidgetTester tester, Widget child, String words) async {
    await tester.pumpWidget(PolariscopeApp(home: Center(child: child)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('button')));
    await tester.pumpAndSettle();
    expect(find.text(words), findsOneWidget);
  }

  for (final atEnd in [false, true]) {
    final edge = atEnd ? 'end' : 'start';
    void inLine(WidgetTester tester, String words) {
      final at = tester.getRect(find.byKey(const ValueKey('button')));
      final said = tester.getRect(find.text(words));
      if (atEnd) {
        expect(said.right, lessThanOrEqualTo(at.right));
        expect(said.left, lessThan(at.left));
      } else {
        expect(said.left, greaterThanOrEqualTo(at.left));
        expect(said.right, greaterThan(at.right));
      }
    }

    testWidgets('a popover lines up with the $edge of its button', (
      tester,
    ) async {
      await show(
        tester,
        PolariscopePopover(
          align: atEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
          builder: (context, anchor) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: anchor.toggle,
            child: button,
          ),
          content: (context, _) => const Text('Only the tasks of this week'),
        ),
        'Only the tasks of this week',
      );
      inLine(tester, 'Only the tasks of this week');
    });

    testWidgets('a menu lines up with the $edge of its button', (tester) async {
      await show(
        tester,
        PolariscopeMenu(
          align: atEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
          entries: const [
            PolariscopeMenuEntry(label: 'Mark as read', onPressed: _nothing),
          ],
          builder: (context, anchor) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: anchor.toggle,
            child: button,
          ),
        ),
        'Mark as read',
      );
      inLine(tester, 'Mark as read');
    });
  }
}
