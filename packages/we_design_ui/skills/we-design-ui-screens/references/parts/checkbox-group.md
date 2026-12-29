# Checkbox group: `WeCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`WeRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`WeTagInput`](multi-select.md) for a list too long to show.
- [`WeCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`WeCheckboxGroup<T>(…)`

- `required List<T> options`: The choices.
- `required String Function(T) labelOf`: The words of a choice.
- `required Set<T> value`: What is on.
- `required ValueChanged<Set<T>>? onChanged`: Called with what is on after a press; null turns the group off.
- `bool Function(T)? isEnabled`: Whether a choice can be used; all can when null.
- `Axis direction = Axis.vertical`: Under each other, or in lines.
- `String? legendText`: The group's name.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether at least one has to be on.
- `String? selectAllLabel`: The words of a checkbox over the others that turns all on or off.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WeCheckboxGroup<String>(
            legendText: 'Send me alerts about',
            helperText: 'Choose at least one.',
            errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
            options: options,
            selectAllLabel: 'All alerts',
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
    ),
  );
}
```
