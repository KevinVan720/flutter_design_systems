# Segmented control: `ClaySegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`ClayTabBar`](tabs.md) for sections with content of their own.
- [`ClayRadio`](radio-group.md) for an answer in a form.
- [`ClayToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`ClaySegmentedButton<T>(…)`

- `required List<ClaySegment<T>> segments`: The segments, two or more.
- `required T selected`: The chosen segment's value.
- `required ValueChanged<T>? onChanged`: Called with the value chosen; null turns it off.
- `bool? expanded`: Whether it fills its row; null: below 600 px of window.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`ClaySegment<T>(…)`

- `required T value`: The value it stands for.
- `required Widget label`: Its text.
- `Widget? icon`: A glyph before its text; under large text the text stands alone.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClaySegmentedButton<String>(
          segments: const [
            ClaySegment(value: 'Week', label: Text('Week')),
            ClaySegment(value: 'Month', label: Text('Month')),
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
