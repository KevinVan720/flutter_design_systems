# Segmented control: `NeumorphicSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`NeumorphicTabBar`](tabs.md) for sections with content of their own.
- [`NeumorphicRadioGroup`](radio-group.md) for an answer in a form.
- [`NeumorphicToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`NeumorphicSegmentedButton<T>(…)`

- `required String semanticLabel`: The text identifying this item or control.
- `required List<NeumorphicButtonSegment<T>> segments`: Available reporting periods in reading order.
- `T? value`: Period currently selected.
- `ValueChanged<T>? onChanged`: Receives the chosen period.

## Its pieces

`NeumorphicButtonSegment<T>(value, …)`

- `T value`: The stable value represented by this segment.
- `required Widget label`: The text identifying this item or control.
- `Widget? icon`: The glyph displayed with the content.
- `String? semanticLabel`: Spoken text when the visible abbreviation needs expansion.
- `bool enabled = true`: Whether the control accepts user interaction.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicSegmentedButton<String>(
          segments: const [
            NeumorphicButtonSegment('Week', label: Text('Week')),
            NeumorphicButtonSegment('Month', label: Text('Month')),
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
