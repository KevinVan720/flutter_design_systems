# Checkbox group: `CyberdeckCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`CyberdeckRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`CyberdeckTagInput`](multi-select.md) for a list too long to show.
- [`CyberdeckCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`CyberdeckCheckboxGroup<T>(…)`

- `required List<T> options`: The options in their order.
- `required String Function(T) labelOf`: The label of an option.
- `Set<T>? value`: The options that are on; null lets it keep its own state.
- `Set<T> initialValue = const {}`: The options that are on at first, if you don't give `value`.
- `ValueChanged<Set<T>>? onChanged`: Called with the options that are on; null disables all of them.
- `bool Function(T)? isEnabled`: Whether an option can be used; null allows all.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `String? selectAllLabel`: The label of a checkbox that turns all on or off; null shows none.
- `Axis direction = Axis.vertical`: Whether they are below each other or beside each other.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckCheckboxGroup<String>(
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
