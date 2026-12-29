# Checkbox group: `HologramCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`HologramRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`HologramMultiSelect`](multi-select.md) for a list too long to show.
- [`HologramCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`HologramCheckboxGroup(…)`

- `required List<Widget> children`: Its checkboxes.
- `String? legendText`: What the group is, over it; a screen reader says it with each checkbox.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it in place of the help.
- `bool required = false`: Whether a choice is required.
- `bool enabled = true`: Whether its words read as on; the checkboxes turn off on their own.

Used with it: [`HologramCheckbox`](checkbox.md).

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramCheckboxGroup(
          legendText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          children: [
            for (final option in options)
              HologramCheckbox(
                label: Text(option),
                value: alerts.contains(option),
                isError: alerts.isEmpty,
                onChanged: (on) => setState(
                  () => on == true ? alerts.add(option) : alerts.remove(option),
                ),
              ),
          ],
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
