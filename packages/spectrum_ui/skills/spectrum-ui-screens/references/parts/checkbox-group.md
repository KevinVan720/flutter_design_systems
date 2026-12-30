# Checkbox group: `SpectrumCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`SpectrumRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`SpectrumTagInput`](multi-select.md) for a list too long to show.
- [`SpectrumCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`SpectrumCheckboxGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: The label of an option.
- `required Set<T> value`: The checked options.
- `required ValueChanged<Set<T>>? onChanged`: Called with the checked options; null disables all of them.
- `bool Function(T)? isEnabled`: Whether an option can be selected; all can when null.
- `Axis direction = Axis.vertical`: Whether the options are below each other or side by side.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `bool? emphasized`: Whether it has the accent colour while it is on, instead of black; when null, as in its form.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether at least one must be checked.
- `String? selectAllLabel`: The label of a checkbox above the options that checks all of them; null shows none.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumCheckboxGroup<String>(
          labelText: 'Send me alerts about',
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
  );
}
```
