# Date range picker: `NeumorphicDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`NeumorphicDatePicker`](date-picker.md) for a single day.
- [`NeumorphicRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`NeumorphicDateRangePicker(…)`

- `RawCalendarController? controller`: Holds the chosen range, the month and the limits.
- `DateTime? firstDate`: The first day that can be chosen, without a `controller`.
- `DateTime? lastDate`: The last day that can be chosen, without a `controller`.
- `RawDateRange? initialDateRange`: The range that is chosen at first, without a `controller`.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by name, such as "Last 7 days", beside the calendar or in a row above it.
- `ValueChanged<RawDateRange?>? onChanged`: Called with the new range.
- `String Function(int)? nightsLabel`: Writes the number of nights after the dates; null uses `NeumorphicLocalizations.nights`.
- `String? errorText`: The error text under it.

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  final stay = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    mode: RawCalendarMode.range,
  );
  @override
  void dispose() {
    stay.dispose();
    super.dispose();
  }

  String bookingSummary(BuildContext context) {
    final start = stay.selectedRange?.start;
    final end = stay.selectedRange?.end;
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
          NeumorphicDateRangePicker(controller: stay),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stay,
            builder: (context, _) => Text(bookingSummary(context)),
          ),
        ],
      ),
    ),
  );
}
```

## Choose a period by its name

A report asks for the same few periods again and again. Press Last 7 days: both days are chosen at once. Choose other days by hand, and no name is marked. In a narrow window the names stand in a row over the days.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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

  final period = RawCalendarController(
    firstDate: DateTime(2025),
    lastDate: today,
    currentDate: today,
    mode: RawCalendarMode.range,
  );
  @override
  void dispose() {
    period.dispose();
    super.dispose();
  }

  String shown(BuildContext context) {
    final start = period.selectedRange?.start;
    final end = period.selectedRange?.end;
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
          NeumorphicDateRangePicker(controller: period, namedRanges: ranges),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: period,
            builder: (context, _) => Text(shown(context)),
          ),
        ],
      ),
    ),
  );
}
```
