import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:nothing_ui/src/parts/popover.dart' show NothingFloating;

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

  for (final (name, field) in [
    (
      'a day',
      NothingDatePicker(
        labelText: 'Due',
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
    ),
    (
      'a span of days',
      NothingDateRangePicker(
        labelText: 'Dates',
        value: NothingDateRange(start: _day, end: _day),
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
    ),
    (
      'a day with a time',
      NothingDateTimePicker(
        labelText: 'Starts',
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
    ),
  ]) {
    testWidgets('the calendar of $name is as wide as its field in a phone\'s '
        'window, and keeps its own width in a wide one', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (window, phone) in [(402.0, true), (1280.0, false)]) {
        for (final direction in TextDirection.values) {
          tester.view.physicalSize = Size(window, 1100);
          await show(tester, field, width: 350, direction: direction);
          final box = tester.getRect(find.byType(field.runtimeType));
          await tester.tap(find.byType(field.runtimeType));
          await tester.pumpAndSettle();
          final open = tester.getRect(find.byType(NothingFloating));
          if (phone) {
            expect(open.left, moreOrLessEquals(box.left, epsilon: 0.5));
            expect(open.right, moreOrLessEquals(box.right, epsilon: 0.5));
            // The days take all of it: a Sunday and its Saturday.
            final days = [
              for (final day in ['13', '19'])
                tester.getRect(find.text(day).last).center.dx,
            ]..sort();
            expect(days.last - days.first, greaterThan(270));
          } else {
            expect(open.width, isNot(moreOrLessEquals(350, epsilon: 5)));
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
        }
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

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
