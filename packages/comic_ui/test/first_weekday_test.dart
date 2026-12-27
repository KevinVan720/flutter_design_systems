// A calendar's weeks begin on the day the reader's language begins them on, unless the app says another.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<String>> _weekdays(
  WidgetTester tester,
  Locale locale,
  Widget calendar,
) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ComicApp(
      locale: locale,
      supportedLocales: [locale],
      home: Center(child: SizedBox(width: 336, child: calendar)),
    ),
  );
  await tester.pumpAndSettle();
  final short = ComicLocalizations.forLocale(locale).weekdaysShort;
  final row = [
    for (var i = 0; i < 7; i++)
      (i, tester.getCenter(find.text(short[i]).first).dx),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [
    for (final (i, _) in row)
      const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ][i],
  ];
}

void main() {
  testWidgets('weeks begin on the day the language begins them on', (
    tester,
  ) async {
    final days = RawCalendarController(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      initialMonth: DateTime(2026, 9),
    );
    addTearDown(days.dispose);
    Widget picker([int? first]) => ComicDatePicker(
      value: DateTime(2026, 9, 7),
      firstWeekday: first,
      onChanged: (_) {},
    );
    Widget calendar([int? first]) =>
        ComicCalendar(controller: days, firstWeekday: first, onChanged: (_) {});
    Widget range([int? first]) => ComicDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      value: RawDateRange(DateTime(2026, 9, 7), DateTime(2026, 9, 9)),
      firstWeekday: first,
    );
    for (final build in [picker, calendar, range]) {
      for (final (code, first) in [('en', 'Sunday'), ('de', 'Monday')]) {
        final row = await _weekdays(tester, Locale(code), build());
        expect(row.first, first, reason: '$code $build');
      }
      final row = await _weekdays(
        tester,
        const Locale('en'),
        build(DateTime.wednesday),
      );
      expect(row.first, 'Wednesday');
    }
  });
}
