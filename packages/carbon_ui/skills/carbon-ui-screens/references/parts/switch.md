# Switch: `CarbonSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`CarbonCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`CarbonRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`CarbonSwitch(…)`

- `required bool value`: On or off.
- `required ValueChanged<bool>? onChanged`: Called with the next value; null turns it off.
- `String? semanticLabel`: What a screen reader calls it.
- `FocusNode? focusNode`: Its focus node.
- `bool small = false`: Carbon's small toggle (32 × 16).
- `String? labelText`: Carbon's `labelText`: what it turns, over it in `label-01`, 16 above, and its name to a screen reader.
- `String? labelA`: Carbon's `labelA`: the text beside it while off (`body-01`, 8 after).
- `String? labelB`: Carbon's `labelB`: the text beside it while on.

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SetReminders extends StatefulWidget {
  const SetReminders({super.key});

  @override
  State<SetReminders> createState() => _SetRemindersState();
}

class _SetRemindersState extends State<SetReminders> {
  bool reminders = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonSwitch(
          semanticLabel: 'Reminders',
          value: reminders,
          onChanged: (next) => setState(() => reminders = next),
        ),
        const SizedBox(height: 12),
        Text(reminders ? 'Reminders on' : 'Reminders off'),
      ],
    ),
  );
}
```
