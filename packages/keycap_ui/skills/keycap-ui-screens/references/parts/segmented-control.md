# Segmented control: `KeycapSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`KeycapTabBar`](tabs.md) for sections with content of their own.
- [`KeycapRadioGroup`](radio-group.md) for an answer in a form.
- [`KeycapToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`KeycapSegmentedButton<T>(…)`

- `required List<KeycapSegment<T>> segments`: The keys.
- `required Set<T> selected`: What is chosen.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new choice; null turns the row off.
- `bool multiSelectionEnabled = false`: Whether several keys can be latched at once.
- `bool emptySelectionAllowed = false`: Whether every key can be let up.
- `bool? expand`: Whether the keys share the row's width; by the screen's width when null (below 600 they do).
- `bool? tray`: Whether the choices lie in one tray, the chosen one a key and the others plain words; the theme's tabTray when null.
- `String? semanticLabel`: The row's name, for a screen reader.

## Its pieces

`KeycapSegment<T>(…)`

- `required T value`: What choosing it gives.
- `required Widget label`: Its legend: a `Text`, or any widget laid out as given.
- `Widget? icon`: A glyph before the legend.
- `String? semanticLabel`: What a screen reader says, when `label` is not enough.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapSegmentedButton<String>(
          segments: const [
            KeycapSegment(value: 'Week', label: Text('Week')),
            KeycapSegment(value: 'Month', label: Text('Month')),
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
