# Segmented control: `GlossSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`GlossTabBar`](tabs.md) for sections with content of their own.
- [`GlossRadio`](radio-group.md) for an answer in a form.
- [`GlossToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`GlossSegmentedButton<T>(…)`

- `required List<GlossSegment<T>> segments`: Available reporting periods in reading order.
- `required T selected`: Period currently selected.
- `required ValueChanged<T>? onChanged`: Receives the chosen period.
- `bool? expanded`: Whether it fills its row; null fills below 600 px and hugs above.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`GlossSegment<T>(…)`

- `required T value`: The value it stands for.
- `required Widget label`: Its text.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `Widget? icon`: A glyph before its text: an `Icon` (sized and coloured by the segment), an SVG, a painted mark.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossSegmentedButton<String>(
          segments: const [
            GlossSegment(value: 'Week', label: Text('Week')),
            GlossSegment(value: 'Month', label: Text('Month')),
          ],
          semanticLabel: 'Reporting period',
          selected: period,
          onChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```
