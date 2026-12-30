# Date range picker: `CivicDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`CivicDateInput`](date-picker.md) for a single day.
- [`CivicRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`CivicDateRangePicker(…)`

- `required RawDateRange? value`: The range chosen, from and to.
- `required ValueChanged<RawDateRange?>? onChanged`: Receives the range typed or chosen.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as “Last 7 days”.
- `String? labelText`: Asks for the range.
- `String? helperText`: An example of the answer.
- `String? errorText`: What to fix; null while the range is fine.
- `String? startLabel`: Names the first date’s boxes.
- `String? endLabel`: Names the last date’s boxes.
- `String? chooseLabel`: The name of the controls that open the calendar, heard and shown as their tooltip.
- `bool isQuestion = false`: Whether the legend is a question of its own on a page that asks a few: it stands at a fieldset's legend size, as `CivicTextField.isQuestion` does.

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:civic_ui/civic_ui.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _date(DateTime day) =>
    '${day.day} ${_months[day.month - 1]} ${day.year}';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  RawDateRange? stay;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicDateRangePicker(
        labelText: 'When is your stay?',
        value: stay,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        onChanged: (range) => setState(() => stay = range),
      ),
      Text(switch (stay) {
        null => 'No dates chosen',
        RawDateRange(:final start, end: null) => 'From ${_date(start)}',
        RawDateRange(:final start, :final end?) =>
          'From ${_date(start)} to ${_date(end)}',
      }),
    ],
  );
}
```

## Choose a period by its name

A report asks for the same few periods again and again. Press Last 7 days: both days are chosen at once. Choose other days by hand, and no name is marked. In a narrow window the names stand in a row over the days.

```dart
import 'package:civic_ui/civic_ui.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _date(DateTime day) =>
    '${day.day} ${_months[day.month - 1]} ${day.year}';

class NamedRanges extends StatefulWidget {
  const NamedRanges({super.key});
  @override
  State<NamedRanges> createState() => _NamedRangesState();
}

class _NamedRangesState extends State<NamedRanges> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);
  static final ranges = [
    const RawNamedDateRange.today('Today'),
    RawNamedDateRange.lastDays(7, 'Last 7 days'),
    RawNamedDateRange.lastDays(30, 'Last 30 days'),
    const RawNamedDateRange.thisMonth('This month'),
    const RawNamedDateRange.lastMonth('Last month'),
  ];

  RawDateRange? period;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicDateRangePicker(
        labelText: 'Which days should the report cover?',
        value: period,
        firstDate: DateTime(2025),
        lastDate: today,
        currentDate: today,
        namedRanges: ranges,
        onChanged: (range) => setState(() => period = range),
      ),
      Text(switch (period) {
        null => 'No dates chosen',
        RawDateRange(:final start, end: null) => 'From ${_date(start)}',
        RawDateRange(:final start, :final end?) =>
          'From ${_date(start)} to ${_date(end)}',
      }),
    ],
  );
}
```
