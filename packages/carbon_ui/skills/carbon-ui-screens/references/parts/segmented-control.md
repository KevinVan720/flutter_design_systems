# Segmented control: `CarbonSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`CarbonTabBar`](tabs.md) for sections with content of their own.
- [`CarbonRadioGroup`](radio-group.md) for an answer in a form.

## How it is made

`CarbonSegmentedButton<T>(…)`

- `required List<CarbonSegment<T>> segments`: The segments, in order.
- `required Set<T> selected`: The chosen values.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new choice; null turns the row off.
- `bool multiSelectionEnabled = false`: Whether several can be chosen.
- `bool emptySelectionAllowed = false`: Whether none may be.
- `bool expand = true`: Whether the segments share the width they are given; when their text don't fit side by side they stack whatever this says.
- `String? semanticLabel`: What a screen reader calls the row.

## Its pieces

`CarbonSegment<T>(…)`

- `required T value`: What it stands for.
- `required String label`: Its label.
- `Widget? icon`: An icon before the label.
- `Widget? badge`: Something after the label, such as a `CarbonBadge`.
- `String? semanticLabel`: The name for a screen reader, such as "Open, 4 tasks"; null uses the label.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSegmentedButton<String>(
          segments: const [
            CarbonSegment(value: 'Week', label: 'Week'),
            CarbonSegment(value: 'Month', label: 'Month'),
          ],
          semanticLabel: 'Reporting period',
          selected: {period},
          onSelectionChanged: (next) => setState(() => period = next.first),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```
