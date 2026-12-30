# Segmented control: `AuroraSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`AuroraTabBar`](tabs.md) for sections with content of their own.
- [`AuroraRadioGroup`](radio-group.md) for an answer in a form.
- [`AuroraToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`AuroraSegmentedButton<T>(…)`

- `required List<AuroraSegment<T>> segments`: The choices. Each `AuroraSegment` has a value and a label.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the chosen value. Null disables the control.
- `bool expand = false`: Whether the segments share the whole width.
- `String? semanticLabel`: The name of the group, for a screen reader.

## Its pieces

`AuroraSegment<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `Widget? icon`: The icon before the label.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraSegmentedButton<String>(
          segments: const [
            AuroraSegment(value: 'Week', label: 'Week'),
            AuroraSegment(value: 'Month', label: 'Month'),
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
