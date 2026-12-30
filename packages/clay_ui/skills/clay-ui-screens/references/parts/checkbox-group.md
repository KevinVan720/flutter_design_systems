# Checkbox group: `ClayCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`ClayRadio`](radio-group.md) when only one answer can be chosen.
- [`ClayTagInput`](multi-select.md) for a list too long to show.
- [`ClayCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`ClayCheckboxGroup<T>(…)`

- `required List<T> options`: Orders, Messages and Offers, in reading order.
- `required String Function(T) labelOf`: Each option's words.
- `Set<T>? value`: The checked options.
- `Set<T> initialValue = const {}`: The options checked at first, if `value` is null.
- `ValueChanged<Set<T>>? onChanged`: Called with the checked options after a press.
- `bool Function(T)? isEnabled`: Whether an option can be changed; null allows all.
- `String? labelText`: The question, over the boxes.
- `String? helperText`: Says how to answer.
- `String? errorText`: Says what to fix in the danger colour; each box takes the danger rim.
- `bool isRequired = false`: Whether it must be answered, which the label shows.
- `String? selectAllLabel`: Adds a box over the options that checks or clears them all.
- `Axis direction = Axis.vertical`: Whether the options are in a column or in a row that wraps.
- `bool inset = true`: Whether the label, the help text and the error text begin where the text of a field does.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayCheckboxGroup<String>(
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
