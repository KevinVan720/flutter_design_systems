# Checkbox group: `AuroraCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`AuroraRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`AuroraTagInput`](multi-select.md) for a list too long to show.
- [`AuroraCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`AuroraCheckboxGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: The label of an option.
- `required Set<T> value`: The checked options.
- `required ValueChanged<Set<T>>? onChanged`: Called with the checked options after a press. Null disables the group.
- `bool Function(T)? isEnabled`: Decides which options can be checked.
- `Axis direction = Axis.vertical`: Whether the boxes are in a column, or in a row that wraps.
- `String? legendText`: The question above the boxes.
- `String? helperText`: Help under the boxes.
- `String? errorText`: An error message under the boxes.
- `bool required = false`: Whether at least one option must be checked. A screen reader says so.
- `String? selectAllLabel`: The label of a box that checks every option. Null leaves that box out.

Used with it: [`AuroraCheckbox`](checkbox.md).

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraCheckbox(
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
        AuroraCheckboxGroup<String>(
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
