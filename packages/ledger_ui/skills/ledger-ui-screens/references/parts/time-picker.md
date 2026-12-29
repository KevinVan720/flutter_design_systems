# Time picker: `LedgerDatePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`LedgerDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`LedgerStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`LedgerDatePicker(…)`

- `required DateTime? value`: Hour and minute of the reminder.
- `required ValueChanged<DateTime>? onChanged`: Receives the updated reminder time.
- `String? labelText`: What the picker is of: the compact line's text, its pills' and its wheels' spoken names and its sheet's title.
- `LedgerDatePickerMode mode = LedgerDatePickerMode.date`: Selects the time controls.
- `LedgerDatePickerPresentation presentation = LedgerDatePickerPresentation.compact`: How it stands.
- `DateTime? firstDate`: The earliest day that may be chosen.
- `DateTime? lastDate`: The latest day that may be chosen.
- `DateTime? currentDate`: The day the calendar rings; none when null.
- `bool use24hFormat = false`: Whether the clock is read on the twenty-four hour face, as it is anyway where the reader's language reads one (German's 21:05).
- `VoidCallback? onClear`: Called when the reader clears a chosen date (an optional one): its sheet then offers Clear beside Done once a date is chosen.
- `String? errorText`: What is wrong, under the picker in the danger ink, as a field writes its error: the pills' rims, or the calendar's closing rule, in the danger red, and the picker heard as invalid, the error as its hint.

## Its pieces

`LedgerDatePickerMode`: `date`, `time`, `dateAndTime`

`LedgerDatePickerPresentation`: `compact`, `inline`, `wheel`

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = DateTime(2026, 11, 12, 9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LedgerDatePicker(
            labelText: 'Reminder',
            mode: LedgerDatePickerMode.time,
            value: reminder,
            onChanged: (next) => setState(() => reminder = next),
          ),
          const SizedBox(height: 12),
          Text(
            "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
          ),
        ],
      ),
    ),
  );
}
```
