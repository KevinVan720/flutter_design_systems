# Checkbox group: `PixelCheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`PixelRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`PixelTagInput`](multi-select.md) for a list too long to show.
- [`PixelCheckbox`](checkbox.md) for a single yes or no.

## How it is made

`PixelCheckboxGroup(…)`

- `required List<Widget> children`: The checkboxes.
- `String? legendText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether at least one must be checked.
- `bool enabled = true`: Whether its label and its help text look enabled.

Used with it: [`PixelCheckbox`](checkbox.md), [`PixelGapY`](page.md), [`PixelGrid`](drawn-in-pixels.md).

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelCheckboxGroup(
          legendText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          children: [
            PixelCheckbox(
              tristate: true,
              value: alerts.length == options.length
                  ? true
                  : alerts.isEmpty
                  ? false
                  : null,
              label: const Text('All alerts'),
              onChanged: (_) => setState(
                () => alerts = alerts.length == options.length
                    ? {}
                    : {...options},
              ),
            ),
            for (final option in options)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: PixelGrid.of(context).art(14),
                ),
                child: PixelCheckbox(
                  value: alerts.contains(option),
                  label: Text(option),
                  onChanged: (next) => setState(
                    () => alerts = next == true
                        ? {...alerts, option}
                        : alerts.difference({option}),
                  ),
                ),
              ),
          ],
        ),
        const PixelGapY(6),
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
