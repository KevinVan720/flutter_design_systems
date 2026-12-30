# Checkbox group: `StudioCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`StudioRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`StudioTagInput`](multi-select.md) for a list too long to show.
- [`StudioCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`StudioCheckboxGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: The label of an option.
- `Set<T>? value`: The checked options; null keeps them inside.
- `Set<T> initialValue = const {}`: The options checked at first, when `value` is null.
- `ValueChanged<Set<T>>? onChanged`: Called with the checked options, in their order; null disables all.
- `String? labelText`: The label above it, as the question.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool required = false`: Whether an answer is needed, which a screen reader says.
- `bool Function(T)? isEnabled`: Whether an option can be changed; null allows all.
- `String? selectAllLabel`: The label of a checkbox for all options, as "Select all"; null has none.
- `Axis direction = Axis.vertical`: Whether the options stand in a column or in a row that wraps.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioCheckboxGroup<String>(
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
        Builder(
          builder: (context) => Text(
            alerts.isEmpty
                ? 'No alerts chosen'
                : 'Alerts: ${[
                    for (final option in const ['Orders', 'Messages', 'Offers'])
                      if (alerts.contains(option)) option,
                  ].join(', ')}',
            style: StudioTheme.of(context).textTheme.body
                .copyWith(color: StudioTheme.of(context).colors.legend),
          ),
        ),
      ],
    ),
  );
}
```
