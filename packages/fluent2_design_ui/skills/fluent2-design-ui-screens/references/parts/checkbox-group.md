# Checkbox group: `Fluent2CheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`Fluent2RadioGroup`](radio-group.md) when only one answer can be chosen.
- [`Fluent2MultiSelect`](multi-select.md) for a list too long to show.
- [`Fluent2Checkbox`](checkbox.md) for a single yes or no.

## How it is made

`Fluent2CheckboxGroup<T>(…)`

- `required List<T> options`: Orders, Messages and Offers, in reading order.
- `required String Function(T) labelOf`: Each option's words.
- `Set<T>? value`: The checked options.
- `Set<T> initialValue = const {}`: The options checked at first while `value` is null.
- `ValueChanged<Set<T>>? onChanged`: Called with the checked options after a press.
- `bool Function(T)? isEnabled`: Whether one option can be changed; all can when null.
- `String? labelText`: The question, the field's label.
- `String? helperText`: Says how to answer, under the boxes.
- `String? errorText`: Says what to fix, Fluent's error validation message; the boxes take the error stroke.
- `bool required = false`: Whether an answer is needed (a red asterisk follows the label).
- `String? selectAllLabel`: Adds Fluent's parent checkbox over the options.
- `Axis direction = Axis.vertical`: Down the page (the default) or along a row.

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
