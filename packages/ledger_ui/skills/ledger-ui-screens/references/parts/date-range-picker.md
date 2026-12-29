# Date range picker: `LedgerDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`LedgerDateField`](date-picker.md) for a single day.
- [`LedgerRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`LedgerDateRangePicker(…)`

- `required DateTime firstDate`: First available day.
- `required DateTime lastDate`: Last available day.
- `required ValueChanged<LedgerDateRange>? onChanged`: Receives the chosen interval.
- `LedgerDateRange? value`: Selected arrival and departure dates.
- `DateTime? currentDate`: The day ringed as today; null: the clock's.
- `int months = 1`: How many months show at once.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as “Last 7 days”.
- `String unit = 'nights'`: What the days between are counted as ("nights", "days").
- `String Function(int)? spanLabel`: How the span is written from the nights between its ends ("4 days", "٤ أيام"), in place of `unit`'s English count; null: `unit`.
- `String? errorText`: What is wrong, under the months in the danger ink, as a field writes its error: the months close on the accountant's rule in the danger red, and the picker is heard as invalid, the error as its hint.

## Its pieces

`LedgerDateRangeField(…)`

- `required LedgerDateRange? value`: The span chosen, or null while none is; a span with no end yet shows as none.
- `required ValueChanged<LedgerDateRange>? onChanged`: Told the span chosen, both its ends set; null holds the field and dims it.
- `required DateTime firstDate`: The earliest day that may be chosen.
- `required DateTime lastDate`: The latest day that may be chosen.
- `String? labelText`: What the span is of, over the line in the small capitals; its spoken name and its sheet's title.
- `String? hintText`: Shown while no span is chosen; ui_core's `dateRangePickerHelpText` ("Select range" in English) when null.
- `String? helperText`: Help under the rule.
- `String? errorText`: What is wrong, under the rule in the danger red.
- `bool isRequired = false`: Whether a span must be chosen.
- `DateTime? currentDate`: The day the sheet's month rings; none when null.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as "Last 7 days", beside the calendar or in a row over it, the one with the days chosen marked.
- `String unit = 'nights'`: The word after the count in the sheet's head, as `LedgerDateRangePicker.unit` reads it.
- `String Function(int)? spanLabel`: The count's words in the sheet's head, as `LedgerDateRangePicker.spanLabel` writes them.
- `FocusNode? focusNode`: Its focus; the field's own when null.
- `bool autofocus = false`

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  LedgerDateRange? stay;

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
          // The same span on a form's line: a press raises the month in a
          // sheet.
          LedgerDateRangeField(
            labelText: 'Stay',
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: stay,
            onChanged: (next) => setState(() => stay = next),
          ),
          const SizedBox(height: 16),
          LedgerDateRangePicker(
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
import 'package:ledger_ui/ledger_ui.dart';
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

  LedgerDateRange? period;

  String shown(BuildContext context) {
    final start = period?.start;
    final end = period?.end;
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
          LedgerDateRangePicker(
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
