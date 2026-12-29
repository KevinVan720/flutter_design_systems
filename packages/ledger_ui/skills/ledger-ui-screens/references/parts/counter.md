# Counter: `LedgerCounter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`LedgerStat`](stat-tile.md) for a figure with its name and its change over time.
- [`LedgerBadge`](badge.md) for a small number beside a name.

## How it is made

`LedgerCounter(value, …)`

- `int value`: The number it goes to.
- `String Function(int)? format`: Writes the number, with a currency or a unit.

Used with it: [`LedgerButton`](button.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ChooseTickets extends StatefulWidget {
  const ChooseTickets({super.key});
  @override
  State<ChooseTickets> createState() => _ChooseTicketsState();
}

class _ChooseTicketsState extends State<ChooseTickets> {
  int tickets = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [const Text('Tickets'), LedgerCounter(tickets)],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              LedgerCounter(tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              LedgerButton(
                const Text('Fewer'),
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
              ),
              LedgerButton.filled(
                const Text('More'),
                onPressed: () => setState(() => tickets++),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
