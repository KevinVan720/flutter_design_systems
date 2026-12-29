# Wheel picker: `LedgerDatePicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`LedgerSelect`](select.md) for a list without such an order.
- [`LedgerRulerPicker`](ruler-picker.md) for a number in a long range.

## How it is made

`LedgerDatePicker(…)`

- `required DateTime? value`: Selected date.
- `required ValueChanged<DateTime>? onChanged`: Receives the date after an adjustment.
- `String? labelText`: What the picker is of: the compact line's text, its pills' and its wheels' spoken names and its sheet's title.
- `LedgerDatePickerMode mode = LedgerDatePickerMode.date`: Whether it sets the day, the time or both.
- `LedgerDatePickerPresentation presentation = LedgerDatePickerPresentation.compact`: Shows the wheel.
- `DateTime? firstDate`: The earliest day that may be chosen.
- `DateTime? lastDate`: The latest day that may be chosen.
- `DateTime? currentDate`: The day the calendar rings; none when null.
- `bool use24hFormat = false`: Whether the clock is read on the twenty-four hour face, as it is anyway where the reader's language reads one (German's 21:05).
- `VoidCallback? onClear`: Called when the reader clears a chosen date (an optional one): its sheet then offers Clear beside Done once a date is chosen.
- `String? errorText`: What is wrong, under the picker in the danger ink, as a field writes its error: the pills' rims, or the calendar's closing rule, in the danger red, and the picker heard as invalid, the error as its hint.

## Its pieces

`LedgerDatePickerMode`: `date`, `time`, `dateAndTime`

`LedgerDatePickerPresentation`: `compact`, `inline`, `wheel`

## Choose a day with a wheel

Choose a day in November. Most design systems show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  var day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LedgerDatePicker(
            labelText: 'Day',
            presentation: LedgerDatePickerPresentation.wheel,
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 11, 30),
            currentDate: DateTime(2026, 11, 12),
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text('November ${day.day}'),
        ],
      ),
    ),
  );
}
```
