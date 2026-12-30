# Segmented control: `TermToggleGroup`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`TermTabBar`](tabs.md) for sections with content of their own.
- [`TermRadio`](radio-group.md) for an answer in a form.

## How it is made

`TermToggleGroup<T>(…)`

- `required List<T> options`: Available reporting periods.
- `required Set<T> selected`: A set containing the chosen period.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `required String Function(T) labelOf`: The label of an option; a screen reader reads it too.
- `Widget Function(T)? labelBuilder`: Builds what is shown for an option in place of its label, such as an icon.
- `bool multiSelectionEnabled = false`: Whether several can be chosen.
- `bool emptySelectionAllowed = false`: Whether pressing the only chosen one clears it.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null allows all.
- `String? semanticLabel`: The name for a screen reader.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  Set<String> period = {'Week'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermToggleGroup<String>(
          options: const ['Week', 'Month'],
          selected: period,
          semanticLabel: 'Reporting period',
          labelOf: (value) => value,
          onSelectionChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: ${period.single}'),
      ],
    ),
  );
}
```
