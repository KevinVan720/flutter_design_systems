# Segmented control: `StreamlineSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`StreamlineTabBar`](tabs.md) for sections with content of their own.
- [`StreamlineRadioGroup`](radio-group.md) for an answer in a form.
- [`StreamlineToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`StreamlineSegmentedButton<T>(…)`

- `required List<StreamlineToggleOption<T>> options`: The choices: each a `StreamlineToggleOption` with a value and a label.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Receives the chosen value; null turns it off.
- `bool expanded = false`: Whether the segments share the whole width.
- `String? semanticLabel`: Names the group for a screen reader.

## Its pieces

`StreamlineToggleOption<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its name, engraved on its key.
- `Widget? icon`: An icon before the name.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineSegmentedButton<String>(
          options: const [
            StreamlineToggleOption(value: 'Week', label: 'Week'),
            StreamlineToggleOption(value: 'Month', label: 'Month'),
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
