# Date range picker: `ExpressiveDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`ExpressiveDatePicker`](date-picker.md) for a single day.
- [`ExpressiveRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`ExpressiveDateRangePicker(…)`

- `DateTime? start`: First day of the stay.
- `DateTime? end`: Last day of the stay.
- `void Function(DateTime?, DateTime?)? onChanged`: Receives the endpoints as they are chosen.
- `DateTime? firstDate`: As `ExpressiveDatePicker.firstDate`.
- `DateTime? lastDate`: As `ExpressiveDatePicker.lastDate`.
- `bool Function(DateTime)? selectableDayPredicate`: As `ExpressiveDatePicker.selectableDayPredicate`.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as “Last 7 days”.
- `int? firstYear`: As `ExpressiveDatePicker.firstYear`.
- `int? lastYear`: As `ExpressiveDatePicker.lastYear`.
- `DateTime? initialMonth`: The month scrolled to first; `start`'s (or `currentDate`'s) when null.
- `ExpressiveDatePickerMode initialMode = ExpressiveDatePickerMode.picker`: The mode shown first.
- `Widget? title`: The header's title; "Select dates" ("Enter dates" typing) when null.
- `bool showModeToggle = true`: Whether the header's mode toggle shows.
- `DateTime? currentDate`: As `ExpressiveDatePicker.currentDate`.
- `int? firstDayOfWeek`: As `ExpressiveDatePicker.firstDayOfWeek`.
- `String? errorText`: What is wrong, under the picker in the error colour, as an `ExpressiveFormField` writes it, and said with the picker as its hint.

## Its pieces

`ExpressiveDatePickerMode`: `picker`, `input`

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  DateTime? arrival;
  DateTime? departure;

  String bookingSummary(BuildContext context) {
    final start = arrival;
    final end = departure;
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
          ExpressiveDateRangePicker(
            title: Text('Stay dates'),
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            start: arrival,
            end: departure,
            onChanged: (start, end) => setState(() {
              arrival = start;
              departure = end;
            }),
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
import 'package:material_expressive_ui/material_expressive_ui.dart';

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

  DateTime? first;
  DateTime? last;

  String shown(BuildContext context) {
    final start = first;
    final end = last;
    if (start == null || end == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveDateRangePicker(
            title: const Text('Period'),
            firstDate: DateTime(2025),
            lastDate: today,
            currentDate: today,
            start: first,
            end: last,
            namedRanges: ranges,
            onChanged: (start, end) => setState(() {
              first = start;
              last = end;
            }),
          ),
          const SizedBox(height: 12),
          Text(shown(context)),
        ],
      ),
    ),
  );
}
```
