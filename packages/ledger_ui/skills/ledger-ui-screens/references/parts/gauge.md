# Gauge: `LedgerGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`LedgerDialPicker`](dial-picker.md) for a value people set.
- [`LedgerProgressRing`](circular-progress.md) for a task that is running.

## How it is made

`LedgerGauge(…)`

- `required double ratio`: What is spent as a share of the budget: 1 is all of it, and more is over it.
- `double? pace`: How much of the month has passed, from 0 to 1, as a line on the bar; null shows none.
- `double budgetAt = 1`: Where the budget is on the bar, from 0 to 1.
- `bool tick = true`: Whether there is a line at the budget.
- `LedgerGaugeTone tone = LedgerGaugeTone.ink`: The colour of the bar.
- `Widget? paceLabel`: The text above the line of `pace`.
- `Widget? startLabel`: The text below the start.
- `Widget? endLabel`: The text below the end.
- `Widget? budgetLabel`: The text below the line of the budget.
- `String? semanticLabel`: The name for a screen reader, which adds the share; null takes `LedgerLocalizations.spent`.

## Its pieces

`LedgerGaugeTone`: `ink`, `accent`

Used with it: [`LedgerButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  // Gigabytes in use, of 100: fine below 60, a warning to 85, full past it.
  double used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      SizedBox(
        width: 320,
        child: LedgerGauge(
          // The disk counts as full at 85 GB of its 100.
          ratio: used / 85,
          budgetAt: 0.85,
          startLabel: const Text('0 GB'),
          endLabel: const Text('100 GB'),
          budgetLabel: const Text('Full at 85 GB'),
          semanticLabel: 'Storage',
        ),
      ),
      LedgerButton(
        const Text('Free 20 GB'),
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
      ),
    ],
  );
}
```
