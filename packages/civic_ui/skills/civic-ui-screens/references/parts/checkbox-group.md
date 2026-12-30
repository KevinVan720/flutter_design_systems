# Checkbox group: `CivicCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`CivicRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`CivicMultiSelect`](multi-select.md) for a list too long to show.
- [`CivicCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`CivicCheckboxGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: The label of an option.
- `String? Function(T)? helperOf`: The help text of an option; null for none.
- `Set<T>? value`: The checked options; when null, the group keeps them itself.
- `Set<T> initialValue = const {}`: The options that are checked at first, when `value` is null.
- `ValueChanged<Set<T>>? onChanged`: Called with the checked options; null disables all of them.
- `bool Function(T)? isEnabled`: Whether an option can be changed; all can when null.
- `String? labelText`: The question.
- `String? helperText`: The help text under the question.
- `String? errorText`: The error text; null when there is no error.
- `bool isPageHeading = false`: Whether the question is the heading of the page, for a page with one question.
- `String? selectAllLabel`: The label of a checkbox above the options that checks all of them; null shows none.
- `Axis direction = Axis.vertical`: Whether the options are one below the other or side by side.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicCheckboxGroup<String>(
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
