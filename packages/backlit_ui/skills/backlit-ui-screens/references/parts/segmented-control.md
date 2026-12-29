# Segmented control: `BacklitSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`BacklitTabBar`](tabs.md) for sections with content of their own.
- [`BacklitRadioGroup`](radio-group.md) for an answer in a form.
- [`BacklitToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`BacklitSegmentedButton<T>(…)`

- `required List<BacklitSegment<T>> segments`: The choices: each a `BacklitSegment` with a value and a label.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Receives the chosen value; null turns it off.
- `bool expanded = false`: Whether the segments share the whole width.
- `String? semanticLabel`: Names the group for a screen reader.

## Its pieces

`BacklitSegment<T>(…)`

- `required T value`: What it stands for.
- `required String label`: Its words.
- `Widget? icon`: An icon before them.
- `String? semanticLabel`: What a screen reader says in place of `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitSegmentedButton<String>(
          segments: const [
            BacklitSegment(value: 'Week', label: 'Week'),
            BacklitSegment(value: 'Month', label: 'Month'),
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
