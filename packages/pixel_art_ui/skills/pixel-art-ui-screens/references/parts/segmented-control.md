# Segmented control: `PixelSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`PixelTabBar`](tabs.md) for sections with content of their own.
- [`PixelRadioGroup`](radio-group.md) for an answer in a form.
- [`PixelToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`PixelSegmentedButton<T>(…)`

- `required List<PixelToggleOption<T>> options`: The segments.
- `required T? value`: The one chosen.
- `required ValueChanged<T>? onChanged`: Called with the new choice; null turns the row off.
- `bool expanded = false`: Whether it fills the width it is given, its choices sharing it: equally while that holds every choice's words on a line, by what each needs after that.
- `String? semanticLabel`: The row's name, for a screen reader.

## Its pieces

`PixelToggleOption<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its words; its name to a screen reader when only its glyph shows.
- `Widget? icon`: A glyph before its words: usually a `PixelIcon`.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`PixelGapY`](page.md).

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelSegmentedButton<String>(
          options: const [
            PixelToggleOption(value: 'Week', label: 'Week'),
            PixelToggleOption(value: 'Month', label: 'Month'),
          ],
          semanticLabel: 'Reporting period',
          value: period,
          onChanged: (next) => setState(() => period = next),
        ),
        const PixelGapY(6),
        Text('Report period: $period'),
      ],
    ),
  );
}
```
