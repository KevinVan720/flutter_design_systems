# Segmented control: `HologramSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`HologramTabs`](tabs.md) for sections with content of their own.
- [`HologramRadioGroup`](radio-group.md) for an answer in a form.
- [`HologramToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`HologramSegmentedButton<T>(…)`

- `required List<HologramToggleOption<T>> options`: The options: `HologramToggleOption`s, each a value with its words and glyph.
- `required T? value`: The option chosen.
- `required ValueChanged<T>? onChanged`: Called with the option chosen; null turns the control off.
- `bool expanded = false`: Whether the options share the width they are given.
- `String? semanticLabel`: What a screen reader calls the control.

## Its pieces

`HologramToggleOption<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: The label, or the name for a screen reader when the group shows only icons.
- `Widget? icon`: The icon.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});

  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramSegmentedButton<String>(
          options: const [
            HologramToggleOption(value: 'Week', label: 'Week'),
            HologramToggleOption(value: 'Month', label: 'Month'),
          ],
          semanticLabel: 'Reporting period',
          value: period,
          onChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```
