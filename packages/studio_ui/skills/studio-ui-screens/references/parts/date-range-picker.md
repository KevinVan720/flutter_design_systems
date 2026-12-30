# Date range picker: `StudioDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`StudioDatePicker`](date-picker.md) for a single day.
- [`StudioRangeFader`](range-slider.md) for a lowest and a highest number.

## How it is made

`StudioDateRangePicker(…)`

- `required StudioDateRange? value`: Selected arrival and departure dates.
- `required ValueChanged<StudioDateRange?>? onChanged`: Receives the chosen interval.
- `required DateTime firstDate`: First available day.
- `required DateTime lastDate`: Last available day.
- `String? labelText`: The label above it.
- `String? hintText`: What it says while empty; when null, the localized `StudioLocalizations.dateRangePickerHintText` ("Choose the days").
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `Widget? helper`: The note under it as a widget, in `helperText`'s place (the widget wins).
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as “Last 7 days”.
- `bool clearable = true`: Whether a Clear key under the calendar empties a field that holds a span; false for a span the form must have.

## Its pieces

`StudioDateRange(…)`

- `required DateTime start`: Its first day.
- `required DateTime end`: Its last day.

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  StudioDateRange? stay;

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
          StudioDateRangePicker(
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
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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

  StudioDateRange? period;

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
          StudioDateRangePicker(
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
