# Segmented control: `WeSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`WeTabBar`](tabs.md) for sections with content of their own.
- [`WeRadioGroup`](radio-group.md) for an answer in a form.
- [`WeToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`WeSegmentedButton<T>(…)`

- `required List<WeSegment<T>> segments`: The choices, in order.
- `required T? value`: The one chosen; null for none yet.
- `required ValueChanged<T>? onChanged`: Called with the choice made; null turns it off.
- `bool expanded = false`: Whether it is as wide as its place, and as high as a button of a form.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`WeSegment<T>(…)`

- `required T value`: What it stands for.
- `required String label`: Its words.
- `Widget? icon`: An icon before them.
- `String? semanticLabel`: What a screen reader says in place of `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeSegmentedButton<String>(
          segments: const [
            WeSegment(value: 'Week', label: 'Week'),
            WeSegment(value: 'Month', label: 'Month'),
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
