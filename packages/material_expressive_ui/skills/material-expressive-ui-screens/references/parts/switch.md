# Switch: `ExpressiveSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`ExpressiveCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`ExpressiveRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`ExpressiveSwitch(…)`

- `required bool value`: Whether reminders are on.
- `ValueChanged<bool>? onChanged`: Applies the new setting immediately.
- `Widget? checkedIcon`: The thumb's content while on: an icon, sized 16dp and coloured by the switch (Compose's `thumbContent`).
- `Widget? uncheckedIcon`: The thumb's content while off.
- `String? semanticLabel`: Names the setting in both states.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveSwitch.mark(…)`: The switch alone, for a row that takes the tap itself (as `ExpressiveSwitchRow` does): no touch target, no ripple, no focus, no drag, only the 52 x 32dp track and thumb with its states' colours. Also takes `bool enabled = true`. Without `onChanged`, `focusNode`, `autofocus`.

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveSwitch(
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
