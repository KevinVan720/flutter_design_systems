# Segmented control: `BrutalSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`BrutalTabBar`](tabs.md) for sections with content of their own.
- [`BrutalRadio`](radio-group.md) for an answer in a form.
- [`BrutalToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`BrutalSegmentedButton<T>(…)`

- `required List<BrutalSegment<T>> segments`: Available reporting periods in reading order.
- `required T value`: Period currently selected.
- `required ValueChanged<T>? onChanged`: Receives the chosen period.
- `bool? expand`: Whether it spans its column; null: below 600 px wide it does.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`BrutalSegment<T>(…)`

- `required T value`: What choosing it sets.
- `required Widget label`: What it says.
- `Widget? icon`: A glyph before the text.
- `String? semanticLabel`: What a screen reader says for it when its text does not name it alone ("Drive, 12 min" for "12 min"); null says `label`.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalSegmentedButton<String>(
          segments: const [
            BrutalSegment(value: 'Week', label: Text('Week')),
            BrutalSegment(value: 'Month', label: Text('Month')),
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
