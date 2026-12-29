# Segmented control: `CyberdeckSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`CyberdeckTabBar`](tabs.md) for sections with content of their own.
- [`CyberdeckRadioGroup`](radio-group.md) for an answer in a form.
- [`CyberdeckToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`CyberdeckSegmentedButton<T>(…)`

- `required List<CyberdeckSegment<T>> segments`: The choices, two to five.
- `required T value`: The current value.
- `required ValueChanged<T>? onChanged`: Called with a new choice; null turns the control off.
- `String? semanticLabel`: The control's name, for a screen reader.

## Its pieces

`CyberdeckSegment<T>(…)`

- `required T value`: What choosing it chooses.
- `required Widget label`: Its text: a `Text` is set in capitals; any other widget is laid out as given.
- `Widget? icon`: A glyph before the text.
- `bool enabled = true`: Whether it can be chosen.
- `String? semanticLabel`: What a screen reader calls it: `label`'s words when null.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckSegmentedButton<String>(
          segments: const [
            CyberdeckSegment(value: 'Week', label: Text('Week')),
            CyberdeckSegment(value: 'Month', label: Text('Month')),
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
