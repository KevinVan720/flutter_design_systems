# Date range picker: `AntDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`AntDatePicker`](date-picker.md) for a single day.
- [`AntRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`AntDateRangePicker(…)`

- `required AntDateRange? value`: The span; null while there is none.
- `required ValueChanged<AntDateRange>? onChanged`: Called with the span once both its ends are there; null turns the field off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `DateTime? currentDate`: The day marked as today; the device's when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as “Last 7 days”.
- `String? labelText`: Its name, over it.
- `String? hintText`: What stands in it on a phone while it is empty; the localized "Select range" when null.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `AntSize? size`: How large it is; its form's size when null, and the middle one outside one.
- `AntFieldVariant? variant`: How its box looks; as its form says when null.
- `String? semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.
- `AntStyle? popupStyle`: The look of the panel under it over `AntThemeData.dropdownStyle`.

## Its pieces

`AntDateRange(…)`

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  AntDateRange? stay;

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
          AntDateRangePicker(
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
import 'package:ant_design_ui/ant_design_ui.dart';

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

  AntDateRange? period;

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
          AntDateRangePicker(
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
