# Switch: `Fluent2Switch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`Fluent2Checkbox`](checkbox.md) for a choice in a form that is sent later.
- [`Fluent2RadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`Fluent2Switch(…)`

- `required bool value`: Whether reminders are on.
- `required ValueChanged<bool>? onChanged`: Applies the new setting immediately.
- `Widget? label`: Names the setting in both states.
- `String? semanticLabel`: What a screen reader says; null says `label`.
- `Fluent2LabelPosition labelPosition = Fluent2LabelPosition.after`: `Fluent2LabelPosition.after`, `Fluent2LabelPosition.before` or `Fluent2LabelPosition.above`.
- `Fluent2SwitchSize size = Fluent2SwitchSize.medium`: Fluent's `size`: medium or small.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`Fluent2LabelPosition`: `before`, `after`, `above`, `below`

`Fluent2SwitchSize`: `medium`, `small`

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Switch(
          label: Text('Reminders'),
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
