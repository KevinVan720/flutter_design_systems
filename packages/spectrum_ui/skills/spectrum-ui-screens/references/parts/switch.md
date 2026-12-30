# Switch: `SpectrumSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`SpectrumCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`SpectrumRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`SpectrumSwitch(…)`

- `required bool value`: Whether the switch is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value. Null disables the switch.
- `Widget? label`: The text beside the switch. Pressing it turns the switch as well.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `bool? emphasized`: Whether a switch that is on is blue and not black.
- `String? semanticLabel`: The name of the switch for a screen reader, when there is no label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumSwitch(
          label: const Text('Reminders'),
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
