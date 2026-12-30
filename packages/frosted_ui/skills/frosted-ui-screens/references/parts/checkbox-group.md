# Checkbox group: `FrostedCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`FrostedRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`FrostedMultiSelect`](multi-select.md) for a list too long to show.
- [`FrostedCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`FrostedCheckboxGroup<T>(…)`

- `required List<T> options`: The options.
- `required String Function(T) labelOf`: The label of an option.
- `Set<T>? value`: The selected options; null leaves them to the widget, which starts with `initialValue`.
- `Set<T> initialValue = const {}`: The options selected at first while `value` is null.
- `ValueChanged<Set<T>>? onChanged`: Called with the selected options; null disables the group.
- `bool Function(T)? isEnabled`: Whether an option can be changed; null for all.
- `String? labelText`: The label above the checkboxes.
- `String? helperText`: The help text below them.
- `String? errorText`: The error message below them; null for none.
- `bool required = false`: Whether an answer is needed.
- `String? selectAllLabel`: The label of a checkbox that selects all or none; null for none.
- `Axis direction = Axis.vertical`: Whether they are below each other or side by side.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FrostedCheckboxGroup<String>(
          labelText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          options: const ['Orders', 'Messages', 'Offers'],
          labelOf: (option) => option,
          selectAllLabel: 'All alerts',
          value: alerts,
          onChanged: (next) => setState(() => alerts = next),
        ),
        const SizedBox(height: 12),
        Text(
          alerts.isEmpty
              ? 'No alerts chosen'
              : 'Alerts: ${[
                  for (final option in const ['Orders', 'Messages', 'Offers'])
                    if (alerts.contains(option)) option,
                ].join(', ')}',
        ),
      ],
    ),
  );
}
```
