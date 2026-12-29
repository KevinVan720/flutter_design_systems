# Segmented control: `ApplianceSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`ApplianceTabBar`](tabs.md) for sections with content of their own.
- [`ApplianceRadio`](radio-group.md) for an answer in a form.
- [`ApplianceToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`ApplianceSegmentedButton<T>(…)`

- `required List<ApplianceSegment<T>> segments`: Available reporting periods in reading order.
- `required T value`: Period currently selected.
- `required ValueChanged<T>? onChanged`: Receives the chosen period.
- `bool? expand`: Whether it spans its column; null: below 600 px wide it does.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`ApplianceSegment<T>(…)`

- `required T value`: What choosing it sets.
- `required Widget label`: What it says: a `Text` in Appliance's lettering (its text said to a screen reader and measured for the positions' width), or any widget as given.
- `Widget? icon`: A glyph before the text.
- `Widget? badge`: A short figure after the words, beside them: an `ApplianceBadge` counting what is new there, say.
- `String? semanticLabel`: What a screen reader says for it when its text does not name it alone, or when `label` is not a `Text`; null says `label`'s words.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSegmentedButton<String>(
          segments: const [
            ApplianceSegment(value: 'Week', label: Text('Week')),
            ApplianceSegment(value: 'Month', label: Text('Month')),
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
