# Checkbox group: `GlassCheckbox`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`GlassRadioGroup`](radio-group.md) when only one answer can be chosen.
- [`GlassTagInput`](multi-select.md) for a list too long to show.

## How it is made

`GlassCheckbox(…)`

- `required bool? value`: Checked (true), clear (false) or mixed (null, with `tristate`).
- `required ValueChanged<bool>? onChanged`: Called with the new value when it is tapped: true for a clear or a mixed box, false for a checked one.
- `bool tristate = false`: Whether `value` may be null, drawn mixed.
- `Widget? label`: Its words, after the box (before it, right to left).
- `GlassControlSize size = GlassControlSize.regular`: How large it is drawn.
- `String? semanticLabel`: What a screen reader calls it; its `label`'s words when null.
- `FocusNode? focusNode`: Its focus node, when the caller moves focus itself.
- `bool autofocus = false`: Whether it takes the focus when it is first shown.
- `Brightness? brightness`: Light or dark; the platform's when null.

## Its pieces

`GlassControlSize`: `mini`, `small`, `regular`, `large`

Used with it: [`GlassSizes`](app-and-page.md).

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _options = ['Orders', 'Messages', 'Offers'];

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) {
    final all = alerts.length == _options.length;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          const Text(
            'Send me alerts about',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          GlassCheckbox(
            label: const Text('All alerts'),
            tristate: true,
            value: all ? true : (alerts.isEmpty ? false : null),
            onChanged: (_) => setState(() => alerts = all ? {} : {..._options}),
          ),
          for (final option in _options)
            Padding(
              // Each box begins under the words of the one they belong to.
              padding: EdgeInsetsDirectional.only(
                start: GlassSizes.isDesktopOf(context) ? 21 : 30,
              ),
              child: GlassCheckbox(
                label: Text(option),
                value: alerts.contains(option),
                onChanged: (on) => setState(
                  () => on == true ? alerts.add(option) : alerts.remove(option),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            alerts.isEmpty
                ? 'Choose at least one alert.'
                : 'Alerts: ${[for (final option in _options)
                    if (alerts.contains(option)) option].join(', ')}',
          ),
        ],
      ),
    );
  }
}
```
