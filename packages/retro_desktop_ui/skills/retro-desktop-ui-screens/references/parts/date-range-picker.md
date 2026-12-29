# Date range picker: `RetroDesktopDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`RetroDesktopDatePicker`](date-picker.md) for a single day.
- [`RetroDesktopRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`RetroDesktopDateRangePicker(…)`

- `required DateTime firstDate`: First available day.
- `required DateTime lastDate`: Last available day.
- `RawDateRange? value`: Selected arrival and departure dates.
- `ValueChanged<RawDateRange?>? onChanged`: Receives the chosen interval.
- `String? labelText`: The text above the readout.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `DateTime? initialMonth`: The month shown first.
- `DateTime? currentDate`: The day marked as today when it first shows; the device's when null.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as “Last 7 days”.
- `String? errorText`: What is wrong, said under the calendar as a field says it, the warning sign leading the words; the calendar's box takes the heavier edge, and a screen reader hears it as invalid, the words as its hint.

## Its pieces

`RetroDesktopDateRangeField(…)`

- `required RawDateRange? value`: The span shown; null, or a span with no end: none yet, and `hintText` stands in the box.
- `required DateTime firstDate`: The first day the dialog offers.
- `required DateTime lastDate`: The last day the dialog offers.
- `ValueChanged<RawDateRange>? onChanged`: Called with the span chosen in the dialog, both its ends set.
- `DateTime? currentDate`: The day the dialog marks as today; the device's when null.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as "Last 7 days", beside the dialog's calendar or in a row over it, the one with the days chosen marked.
- `String? labelText`: The field's name, drawn above its box and spoken as its name.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? hintText`: What the box says while there is no span.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `hintText`.
- `String? helperText`: Supporting text under the box; an error takes their place.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: What is wrong, under the box after the warning sign, the box's edge heavier.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `String? semanticLabel`: The name a screen reader speaks when there is no `labelText`.
- `FocusNode? focusNode`: Optional externally owned focus.
- `bool autofocus = false`: Requests focus when mounted.

Used with it: [`RetroDesktopSurface`](page.md).

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The same span in a field: a press opens the range picker in
            // a dialog.
            RetroDesktopDateRangeField(
              labelText: 'Dates of stay',
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              value: stay,
              onChanged: (next) => setState(() => stay = next),
            ),
            const SizedBox(height: 16),
            RetroDesktopDateRangePicker(
              labelText: 'Stay',
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              initialMonth: DateTime(2026, 11, 12),
              value: stay,
              onChanged: (next) => setState(() => stay = next),
            ),
            const SizedBox(height: 12),
            Text(bookingSummary(context)),
          ],
        ),
      ),
    ),
  );
}
```

## Choose a period by its name

A report asks for the same few periods again and again. Press Last 7 days: both days are chosen at once. Choose other days by hand, and no name is marked. In a narrow window the names stand in a row over the days.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    constraints: const BoxConstraints(maxWidth: 720),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopDateRangePicker(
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
    ),
  );
}
```
