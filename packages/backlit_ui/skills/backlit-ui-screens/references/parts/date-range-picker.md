# Date range picker: `BacklitDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`BacklitDatePicker`](date-picker.md) for a single day.
- [`BacklitRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`BacklitDateRangePicker(…)`

- `required BacklitDateRange? value`: The chosen span.
- `required ValueChanged<BacklitDateRange>? onChanged`: Called with the span chosen; null disables it.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `String? labelText`: The words over it.
- `String? hintText`: Shown while no span is chosen.
- `String? helperText`: Help under it.
- `String? errorText`: An error under it.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: Today; the clock's day when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as “Last 7 days”.
- `FocusNode? focusNode`: Its focus.
- `BacklitStyle? calendarStyle`: The calendar's look over `BacklitThemeData.calendarStyle`.

## Its pieces

`BacklitDateRange(…)`

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:backlit_ui/backlit_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  BacklitDateRange? stay;

  String bookingSummary(BuildContext context) {
    final range = stay;
    if (range == null) return 'Choose an arrival date';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Stay: ${dates.formatMediumDate(range.start)} – ${dates.formatMediumDate(range.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BacklitDateRangePicker(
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
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:backlit_ui/backlit_ui.dart';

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

  BacklitDateRange? period;

  String shown(BuildContext context) {
    final range = period;
    if (range == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(range.start)} – ${dates.formatMediumDate(range.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BacklitDateRangePicker(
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
