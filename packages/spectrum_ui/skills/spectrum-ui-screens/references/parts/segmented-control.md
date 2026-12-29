# Segmented control: `SpectrumSegmentedControl`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`SpectrumTabs`](tabs.md) for sections with content of their own.
- [`SpectrumRadioGroup`](radio-group.md) for an answer in a form.
- [`SpectrumToggleButtonGroup`](toggle-group.md) for options that can be on together.

## How it is made

`SpectrumSegmentedControl<T>(…)`

- `required List<SpectrumSegment<T>> segments`: The choices. Each `SpectrumSegment` has a value and a label.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the chosen value. Null disables the control.
- `bool expand = false`: Whether the segments share the whole width.
- `String? semanticLabel`: The name of the group, for a screen reader.

## Its pieces

`SpectrumSegment<T>(…)`

- `required T value`: What it stands for.
- `required String label`: Its words; what a screen reader says where only the `icon` shows.
- `Widget? icon`: An icon before them.
- `bool showsLabel = true`: Whether the words show beside the `icon`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumSegmentedControl<String>(
          segments: const [
            SpectrumSegment(value: 'Week', label: 'Week'),
            SpectrumSegment(value: 'Month', label: 'Month'),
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
