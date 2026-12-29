# Date range picker: `KeycapDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`KeycapDateField`](date-picker.md) for a single day.
- [`KeycapRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`KeycapDateRangePicker(…)`

- `required RawDateRange? value`: The days chosen.
- `required ValueChanged<RawDateRange>? onChanged`: Called with a whole range; null turns it off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last.
- `String? labelText`: The label above the key.
- `Widget? label`: The label as a widget, in place of `labelText`'s text.
- `Widget? helper`: Help as a widget, in place of `helperText`'s.
- `Widget? error`: What is wrong as a widget, in place of `errorText`'s.
- `String? hintText`: What the key says before days are chosen; null says "Choose the days" in English and ui_core's `dateRangePickerHelpText` in another language.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it.
- `String? semanticLabel`: Its name, for a screen reader, when there is no `labelText`.
- `DateTime? currentDate`: Today; the clock's when null.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as “Last 7 days”.
- `bool well = false`: Whether it lies in a well, as a form's text fields do, not on a key.

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
          KeycapDateRangePicker(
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
import 'package:keycap_ui/keycap_ui.dart';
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
          KeycapDateRangePicker(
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
