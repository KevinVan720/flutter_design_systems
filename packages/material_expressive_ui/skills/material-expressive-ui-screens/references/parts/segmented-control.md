# Segmented control: `ExpressiveSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`ExpressiveTabBar`](tabs.md) for sections with content of their own.
- [`ExpressiveRadioGroup`](radio-group.md) for an answer in a form.
- [`ExpressiveToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`ExpressiveSegmentedButton<T>(…)`

- `required List<ExpressiveButtonSegment<T>> segments`: Available reporting periods in reading order.
- `required T? value`: Period currently selected.
- `required ValueChanged<T>? onChanged`: Receives the chosen period.
- `ExpressiveToggleButtonKind kind = ExpressiveToggleButtonKind.filled`: The segments' toggle-button kind.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size (`ConnectedButtonGroup*Tokens`).
- `bool? expand`: Share its column's width equally between the segments at every window width (Compose's samples weight each segment 1), a form's choice as wide as the fields over it; false: each segment takes its own width.

## Its pieces

`ExpressiveButtonSegment<T>(value, label, …)`

- `T value`: What choosing the segment selects.
- `Widget label`: The segment's label.
- `Widget? icon`: A leading icon, drawn filled while selected.
- `bool enabled = true`: Whether the segment can be chosen.

`ExpressiveButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`ExpressiveToggleButtonKind`: `filled`, `elevated`, `tonal`, `outlined`

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveSegmentedButton<String>(
          segments: const [
            ExpressiveButtonSegment('Week', Text('Week')),
            ExpressiveButtonSegment('Month', Text('Month')),
          ],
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
