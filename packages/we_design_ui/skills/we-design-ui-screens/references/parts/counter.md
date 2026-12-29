# Counter: `WeCounter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`WeStat`](stat-tile.md) for a figure with its name and its change over time.
- [`WeBadge`](badge.md) for a small number beside a name.

## How it is made

`WeCounter(…)`

- `required num value`: The number.
- `String Function(num)? format`: Writes the number, with the reader's marks and a unit; null: as Dart writes it.
- `TextStyle? textStyle`: The digits' style, over the `DefaultTextStyle`.

Used with it: [`WeButton`](button.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
            children: [
              const Text('Tickets'),
              WeCounter(value: tickets),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              WeCounter(value: tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              WeButton(
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                child: const Text('Fewer'),
              ),
              WeButton(
                onPressed: () => setState(() => tickets++),
                child: const Text('More'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
