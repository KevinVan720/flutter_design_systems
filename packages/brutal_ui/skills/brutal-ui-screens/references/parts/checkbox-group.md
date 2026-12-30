# Checkbox group: `BrutalCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`BrutalRadio`](radio-group.md) when only one answer can be chosen.
- [`BrutalTagInput`](multi-select.md) for a list too long to show.
- [`BrutalCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`BrutalCheckboxGroup<T>(…)`

- `required List<T> options`: The values, in their order.
- `required String Function(T) labelOf`: The text beside the checkbox of a value.
- `Set<T>? value`: The checked values.
- `Set<T> initialValue = const {}`: The values that are checked at first while `value` is null.
- `ValueChanged<Set<T>>? onChanged`: Called with the checked values after each change; null disables the group.
- `bool Function(T)? isEnabled`: Whether a value can be changed; null allows all.
- `String? labelText`: The label above the group.
- `String? helperText`: The help text below the group.
- `String? errorText`: The error text below the group, in red; null for none.
- `bool required = false`: Whether an answer is needed, which the label says.
- `String? selectAllLabel`: The text of the checkbox for all; null for none.
- `Axis direction = Axis.vertical`: Whether the checkboxes are one below the other or in a row.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalCheckboxGroup<String>(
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
