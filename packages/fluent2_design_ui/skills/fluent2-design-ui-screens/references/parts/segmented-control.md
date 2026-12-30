# Segmented control: `Fluent2SegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`Fluent2TabList`](tabs.md) for sections with content of their own.
- [`Fluent2RadioGroup`](radio-group.md) for an answer in a form.
- [`Fluent2ToolbarToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`Fluent2SegmentedButton<T>(…)`

- `required List<Fluent2ButtonSegment<T>> segments`: Available reporting periods in reading order.
- `required T value`: Period currently selected.
- `required ValueChanged<T>? onChanged`: Receives the chosen period.
- `required String semanticLabel`: The name for a screen reader.
- `Fluent2SegmentedButtonSize size = Fluent2SegmentedButtonSize.medium`: The size.
- `bool expand = false`: Whether it fills the width on a phone.

## Its pieces

`Fluent2ButtonSegment<T>(value, label, …)`

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `bool enabled = true`: Whether it can be selected.

`Fluent2SegmentedButtonSize`: `small`, `medium`, `large`

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2SegmentedButton<String>(
          segments: const [
            Fluent2ButtonSegment('Week', 'Week'),
            Fluent2ButtonSegment('Month', 'Month'),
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
