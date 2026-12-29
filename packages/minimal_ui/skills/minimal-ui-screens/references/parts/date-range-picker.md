# Date range picker: `MinimalDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`MinimalDatePicker`](date-picker.md) for a single day.
- [`MinimalRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`MinimalDateRangePicker(…)`

- `required DateTime firstDate`: First available day.
- `required DateTime lastDate`: Last available day.
- `RawDateRange? value`: Selected arrival and departure dates.
- `ValueChanged<RawDateRange>? onChanged`: Receives the chosen interval.
- `String? labelText`: The row's name, over the box; also its name for a screen reader.
- `String? hintText`: What the row shows with no range.
- `DateTime? currentDate`: The day marked as today (a bar under its figure); the device's unstated.
- `int? firstWeekday`: The weekday a week starts on; null takes the locale's (`MinimalLocalizations.firstDayOfWeek`: Sunday in English).
- `bool Function(DateTime)? selectable`: Which days can be chosen, beside the bounds; null for all.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as “Last 7 days”.
- `String? errorText`: What is wrong, under the field in the destructive colour, as a `MinimalFormField` prints it; the field's border and focus ring turn destructive and it is heard as invalid.
- `bool invalid = false`: Whether the range is wrong with no message of its own (shadcn/ui's `aria-invalid`): the border and the focus ring in the destructive colour, heard as invalid.

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  RawDateRange? stay;

  String bookingSummary(BuildContext context) {
    final start = stay?.start;
    final end = stay?.end;
    if (start == null) return 'Choose an arrival date';
    final dates = RawWidgetsLocalizations.of(context);
    if (end == null) return 'Arrival: ${dates.formatMediumDate(start)}';
    return 'Stay: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalDateRangePicker(
            labelText: 'Stay',
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: stay,
            onChanged: (next) => setState(() => stay = next),
          ),
          const SizedBox(height: 12),
          Text(bookingSummary(context)),
        ],
      ),
    ),
  );
}
```

## Choose a period by its name

A report asks for the same few periods again and again. Press Last 7 days: both days are chosen at once. Choose other days by hand, and no name is marked. In a narrow window the names stand in a row over the days.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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

  String shown(BuildContext context) {
    final start = period?.start;
    final end = period?.end;
    if (start == null || end == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalDateRangePicker(
            labelText: 'Period',
            firstDate: DateTime(2025),
            lastDate: today,
            currentDate: today,
            value: period,
            namedRanges: ranges,
            onChanged: (next) => setState(() => period = next),
          ),
          const SizedBox(height: 12),
          Text(shown(context)),
        ],
      ),
    ),
  );
}
```
