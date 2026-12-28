// Ranges with a name in the date range picker: "Last 7 days".
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/named_date_ranges.dart';

void main() {
  testNamedDateRanges(
    app: (child, direction) => CyberdeckApp(
      debugShowCheckedModeBanner: false,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: child,
    ),
    calendar: (tested) => CyberdeckCalendar(
      mode: RawCalendarMode.range,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      selectedRange: tested.value,
      onRangeChanged: (range) {
        if (range!.isComplete) tested.onChanged(range);
      },
      namedRanges: tested.namedRanges,
    ),
    field: (tested) => CyberdeckDateRangePicker(
      labelText: 'Period',
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      value: tested.value,
      onChanged: (range) {
        if (range!.isComplete) tested.onChanged(range);
      },
      namedRanges: tested.namedRanges,
    ),
    // Each day is a cut box of its own.
    oneBand: false,
  );

  testWidgets('a turned month neither tells the range nor closes its picker', (
    tester,
  ) async {
    final told = <RawDateRange?>[];
    await tester.pumpWidget(
      CyberdeckApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 340,
            child: CyberdeckDateRangePicker(
              firstDate: DateTime(2026),
              lastDate: DateTime(2026, 12, 31),
              value: RawDateRange(DateTime(2026, 10, 5), DateTime(2026, 10, 9)),
              onChanged: told.add,
              namedRanges: [
                RawNamedDateRange(
                  'That week',
                  (_, _) => RawDateRange(
                    DateTime(2026, 10, 5),
                    DateTime(2026, 10, 9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(CyberdeckDateRangePicker));
    await tester.pumpAndSettle();
    final calendar = find.byType(CyberdeckCalendar);
    await tester.tap(
      find
          .descendant(of: calendar, matching: find.byType(CyberdeckIconButton))
          .first,
    );
    await tester.pumpAndSettle();
    expect(told, isEmpty);
    expect(calendar, findsOne);

    // The name chosen already closes it, as an option of a select does.
    await tester.tap(find.text('That week'));
    await tester.pumpAndSettle();
    expect(told, hasLength(1));
    expect(calendar, findsNothing);
  });
}
