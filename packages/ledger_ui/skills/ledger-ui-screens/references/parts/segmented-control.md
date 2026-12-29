# Segmented control: `LedgerSegmentedControl`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`LedgerTabs`](tabs.md) for sections with content of their own.
- [`LedgerRadio`](radio-group.md) for an answer in a form.
- [`LedgerToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`LedgerSegmentedControl<T>(…)`

- `required List<T> options`: Available reporting periods in reading order.
- `required T value`: Period currently selected.
- `ValueChanged<T>? onChanged`: Receives the chosen period.
- `String Function(T)? labelOf`: The text of each segment; null: the value's `toString()`.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerSegmentedControl<String>(
          options: const ['Week', 'Month'],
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
