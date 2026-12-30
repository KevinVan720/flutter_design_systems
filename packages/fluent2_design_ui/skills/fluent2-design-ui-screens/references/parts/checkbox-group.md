# Checkbox group: `Fluent2CheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`Fluent2RadioGroup`](radio-group.md) when only one answer can be chosen.
- [`Fluent2MultiSelect`](multi-select.md) for a list too long to show.
- [`Fluent2Checkbox`](checkbox.md) for a single yes or no.

## How it is made

`Fluent2CheckboxGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: Returns the label of an option.
- `Set<T>? value`: The checked options; when null, the group keeps them itself.
- `Set<T> initialValue = const {}`: The options that are checked at first, without a `value`.
- `ValueChanged<Set<T>>? onChanged`: Called with the checked options; null disables the group.
- `bool Function(T)? isEnabled`: Whether an option can be changed; all can when null.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text; null when all is well.
- `bool required = false`: Whether a red asterisk shows that an answer is required.
- `String? selectAllLabel`: The label of a box above the others that checks or unchecks them all; null shows none.
- `Axis direction = Axis.vertical`: Whether the boxes are one below the other or side by side.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2CheckboxGroup<String>(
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
