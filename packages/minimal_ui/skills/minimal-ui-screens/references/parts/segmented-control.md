# Segmented control: `MinimalSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`MinimalTabBar`](tabs.md) for sections with content of their own.
- [`MinimalRadioGroup`](radio-group.md) for an answer in a form.
- [`MinimalToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`MinimalSegmentedButton<T>(…)`

- `required List<MinimalButtonSegment<T>> segments`: Available reporting periods in reading order.
- `required T value`: Period currently selected.
- `ValueChanged<T>? onChanged`: Receives the chosen period.
- `String? semanticLabel`: What the choice is about, announced before the segments.
- `bool small = false`: The 28 px register, for a toolbar or a dense header.
- `bool expand = true`: Fill the available width (the default), or hug the labels.

## Its pieces

`MinimalButtonSegment<T>(value, label, …)`

- `T value`: What choosing this segment reports.
- `Widget label`: The segment's words.
- `Widget? icon`: A glyph before the text.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSegmentedButton<String>(
          segments: const [
            MinimalButtonSegment('Week', Text('Week')),
            MinimalButtonSegment('Month', Text('Month')),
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
