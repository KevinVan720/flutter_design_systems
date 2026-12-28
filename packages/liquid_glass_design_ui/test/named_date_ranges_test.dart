// Stretches of days with a name in the calendar: "Last 7 days".
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/named_date_ranges.dart';

void main() {
  testNamedDateRanges(
    app: (child, direction) => GlassApp(
      debugShowCheckedModeBanner: false,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: child,
    ),
    calendar: (tested) => GlassCalendar.range(
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      range: tested.value,
      onRangeChanged: tested.onChanged,
      namedRanges: tested.namedRanges,
    ),
    // iOS's calendar has its days further from the start than from the end.
    offMiddle: 3.5,
  );

  testWidgets('without names the calendar stands as before', (tester) async {
    Widget calendar(List<RawNamedDateRange> names) => GlassApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 380,
          child: GlassCalendar.range(
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 18),
            range: null,
            onRangeChanged: (_) {},
            namedRanges: names,
          ),
        ),
      ),
    );
    await tester.pumpWidget(calendar(const []));
    final alone = tester.getRect(find.byType(GlassCalendar));
    await tester.pumpWidget(
      calendar([RawNamedDateRange.lastDays(7, 'Last 7 days')]),
    );
    final named = tester.getRect(find.byType(GlassCalendar));
    expect(named.width, alone.width);
    // A row of chips over it, and the gap under them.
    expect(named.height - alone.height, inInclusiveRange(32, 60));
  });
}
