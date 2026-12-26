import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

final _first = DateTime(2020), _last = DateTime(2030);
final _day = DateTime(2026, 12, 26);

Finder _band() => find.byWidgetPredicate(
  (w) => w is ColoredBox && w.color == NothingColors.dark.band,
);

void main() {
  testWidgets('a calendar has its month in the middle, one letter a weekday '
      'and only its own days', (tester) async {
    await show(
      tester,
      NothingCalendar(
        firstDate: _first,
        lastDate: _last,
        selectedDate: _day,
        onDateChanged: (_) {},
      ),
    );
    final calendar = tester.getRect(find.byType(NothingCalendar));
    expect(
      tester.getRect(find.text('December 2026')).center.dx,
      moreOrLessEquals(calendar.center.dx, epsilon: 1),
    );
    expect(find.text('W'), findsOne);
    expect(find.text('T'), findsExactly(2));
    // November's 30 and January's 2 would be a second one of each.
    expect(find.text('30'), findsOne);
    expect(find.text('2'), findsOne);
    expect(_band(), findsNothing);
  });

  testWidgets('a date field opens a popover with the day over its month, and '
      'a press takes a day', (tester) async {
    DateTime? taken;
    await show(
      tester,
      NothingDatePicker(
        labelText: 'Due',
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (next) => taken = next,
      ),
    );
    await tester.tap(find.byType(NothingDatePicker));
    await tester.pumpAndSettle();
    expect(_band(), findsOne);
    expect(find.descendant(of: _band(), matching: find.text('2026')), findsOne);
    await tester.tap(find.text('17'));
    await tester.pumpAndSettle();
    expect(taken, DateTime(2026, 12, 17));
    expect(_band(), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('under a finger on a phone it is a dialog that asks', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 911);
    addTearDown(tester.view.reset);
    DateTime? taken;
    Future<void> open() async {
      await tester.tap(find.byType(NothingDatePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('17'));
      await tester.pumpAndSettle();
    }

    await show(
      tester,
      NothingDatePicker(
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (next) => taken = next,
      ),
    );
    await open();
    expect(taken, isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(taken, isNull);
    expect(_band(), findsNothing);
    await open();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(taken, DateTime(2026, 12, 17));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('an app can ask for a day itself', (tester) async {
    late Future<DateTime?> answer;
    await show(
      tester,
      Builder(
        builder: (context) => NothingButton(
          onPressed: () => answer = showNothingDatePicker(
            context: context,
            initialDate: _day,
            firstDate: _first,
            lastDate: _last,
          ),
          child: const Text('Ask'),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // It fades in like any other dialog.
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.text('December 2026'),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    expect(await answer, DateTime(2026, 12, 3));
  });
}
