# Segmented control: `StudioSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`StudioTabBar`](tabs.md) for sections with content of their own.
- [`StudioRadio`](radio-group.md) for an answer in a form.
- [`StudioToggleBank`](toggle-group.md) for options that can be on together.

## How it is made

`StudioSegmentedButton<T>(…)`

- `required List<StudioSegment<T>> segments`: Available reporting periods in reading order.
- `required T value`: Period currently selected.
- `required ValueChanged<T>? onChanged`: Receives the chosen period.
- `bool? expand`: Whether it spans its column; null: below 600 px wide it does.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`StudioSegment<T>(…)`

- `required T value`: What choosing it sets.
- `required Widget label`: Its legend.
- `Widget? icon`: A glyph before the legend.
- `String? semanticLabel`: What a screen reader calls it, when not its `label`.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioSegmentedButton<String>(
          segments: const [
            StudioSegment(value: 'Week', label: Text('Week')),
            StudioSegment(value: 'Month', label: Text('Month')),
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
