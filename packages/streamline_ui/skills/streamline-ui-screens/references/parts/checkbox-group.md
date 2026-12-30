# Checkbox group: `StreamlineCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`StreamlineRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`StreamlineMultiSelect`](multi-select.md) for a list too long to show.
- [`StreamlineCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`StreamlineCheckboxGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: The label of an option.
- `required Set<T> value`: The checked options.
- `required ValueChanged<Set<T>>? onChanged`: Called with the new set; null disables the group.
- `bool Function(T)? isEnabled`: Whether an option can be changed; null allows all.
- `String? legendText`: The label above the group.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `String? selectAllLabel`: The label of a checkbox above the others that checks or clears them all; null shows none.
- `Axis direction = Axis.vertical`: Whether it is a column, or a row that wraps.

Used with it: [`StreamlineCheckbox`](checkbox.md).

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  static const options = ['Orders', 'Messages', 'Offers'];
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StreamlineCheckbox(
          tristate: true,
          value: alerts.length == options.length
              ? true
              : alerts.isEmpty
              ? false
              : null,
          label: const Text('All alerts'),
          onChanged: (_) => setState(
            () => alerts = alerts.length == options.length ? {} : {...options},
          ),
        ),
        const SizedBox(height: 12),
        StreamlineCheckboxGroup<String>(
          legendText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          options: options,
          labelOf: (option) => option,
          value: alerts,
          onChanged: (next) => setState(() => alerts = next),
        ),
        const SizedBox(height: 12),
        Text(
          alerts.isEmpty
              ? 'No alerts chosen'
              : 'Alerts: ${options.where(alerts.contains).join(', ')}',
        ),
      ],
    ),
  );
}
```
