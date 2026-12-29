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
- `required String semanticLabel`: What a screen reader calls the group.
- `Fluent2SegmentedButtonSize size = Fluent2SegmentedButtonSize.medium`: Fluent's `size`: how large it is drawn.
- `bool expand = false`: Whether it fills its row's width, the segments sharing it.

## Its pieces

`Fluent2ButtonSegment<T>(value, label, …)`

- `T value`: The value the segment stands for.
- `String label`: The segment's words.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `Widget? icon`: The glyph before `label`; null shows none.
- `bool enabled = true`: False draws the segment disabled; it cannot be chosen.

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
