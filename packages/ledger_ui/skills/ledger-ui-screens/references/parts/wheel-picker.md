# Wheel picker: `LedgerDatePicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`LedgerSelect`](select.md) for a list without such an order.
- [`LedgerRulerPicker`](ruler-picker.md) for a number in a long range.

## How it is made

`LedgerDatePicker(…)`

- `required DateTime? value`: The day and the time; null for none yet.
- `required ValueChanged<DateTime>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label, and the title of the sheet; null takes `LedgerLocalizations.date`.
- `LedgerDatePickerMode mode = LedgerDatePickerMode.date`: Whether it picks a day, a time or both.
- `LedgerDatePickerPresentation presentation = LedgerDatePickerPresentation.compact`: Its form.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `DateTime? currentDate`: The day marked as today; null marks none.
- `bool use24hFormat = false`: Whether to use the 24-hour clock where the app's language doesn't.
- `VoidCallback? onClear`: Called when the date is cleared; null shows no button for it.
- `String? errorText`: The error text under it.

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
