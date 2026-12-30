# Segmented control: `RetroDesktopSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`RetroDesktopTabBar`](tabs.md) for sections with content of their own.
- [`RetroDesktopRadioGroup`](radio-group.md) for an answer in a form.
- [`RetroDesktopToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`RetroDesktopSegmentedButton<T>(…)`

- `required Widget label`: The visible or accessible name of this part.
- `required List<RetroDesktopButtonSegment<T>> segments`: Available reporting periods in reading order.
- `T? value`: Period currently selected.
- `ValueChanged<T>? onChanged`: Receives the chosen period.
- `bool showLabel = true`: Whether the label stands visibly with it; without, the label is its name for a screen reader alone.
- `double rowSegmentWidth = 120`: The width reserved for each segment beside other controls in a row; words that need more have it.

## Its pieces

`RetroDesktopButtonSegment<T>(value, label, …)`

- `T value`: The current value to display or edit.
- `String label`: The visible or accessible name of this part.
- `Widget? icon`: The glyph shown with the content.
- `String? name`: The name identifying this item.
- `bool enabled = true`: Whether the part accepts user interaction.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSegmentedButton<String>(
            segments: const [
              RetroDesktopButtonSegment('Week', 'Week'),
              RetroDesktopButtonSegment('Month', 'Month'),
            ],
            label: Text('Reporting period'),
            value: period,
            onChanged: (next) => setState(() => period = next),
          ),
          const SizedBox(height: 12),
          Text('Report period: $period'),
        ],
      ),
    ),
  );
}
```
