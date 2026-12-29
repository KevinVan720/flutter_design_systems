# Inline calendar: `LedgerDatePicker`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`LedgerDateField`](date-picker.md) for a date in a form.

## How it is made

`LedgerDatePicker(…)`

- `required DateTime? value`: Day marked on the grid.
- `required ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `String? labelText`: What the picker is of: the compact line's text, its pills' and its wheels' spoken names and its sheet's title.
- `LedgerDatePickerMode mode = LedgerDatePickerMode.date`: Whether it sets the day, the time or both.
- `LedgerDatePickerPresentation presentation = LedgerDatePickerPresentation.compact`: Keeps the date picker open inline.
- `DateTime? firstDate`: First day available.
- `DateTime? lastDate`: Last day available.
- `DateTime? currentDate`: The day the calendar rings; none when null.
- `bool use24hFormat = false`: Whether the clock is read on the twenty-four hour face, as it is anyway where the reader's language reads one (German's 21:05).
- `VoidCallback? onClear`: Called when the reader clears a chosen date (an optional one): its sheet then offers Clear beside Done once a date is chosen.
- `String? errorText`: What is wrong, under the picker in the danger ink, as a field writes its error: the pills' rims, or the calendar's closing rule, in the danger red, and the picker heard as invalid, the error as its hint.

## Its pieces

`LedgerDatePickerMode`: `date`, `time`, `dateAndTime`

`LedgerDatePickerPresentation`: `compact`, `inline`, `wheel`

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  var day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LedgerDatePicker(
            presentation: LedgerDatePickerPresentation.inline,
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text(
            'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
          ),
        ],
      ),
    ),
  );
}
```
