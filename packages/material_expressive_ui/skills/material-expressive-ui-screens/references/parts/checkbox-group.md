# Checkbox group: `ExpressiveCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`ExpressiveRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`ExpressiveMultiSelect`](multi-select.md) for a list too long to show.
- [`ExpressiveCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`ExpressiveCheckboxGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: The label of an option.
- `Set<T>? value`: The checked options.
- `Set<T> initialValue = const {}`: The options checked at first, when `value` is null.
- `ValueChanged<Set<T>>? onChanged`: Called with the checked options, in the order of `options`; null disables all of them.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it must be filled in.
- `bool Function(T)? isEnabled`: Whether an option can be used; null for all of them.
- `String? selectAllLabel`: The label of a checkbox for all options, as "Select all"; null has none.
- `Axis direction = Axis.vertical`: Whether the checkboxes stand below each other or in a row, which continues on the next line when it is full.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveCheckboxGroup<String>(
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
