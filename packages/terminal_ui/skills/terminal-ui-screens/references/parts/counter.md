# Counter: `TermCounter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`TermStat`](stat-tile.md) for a figure with its name and its change over time.
- [`TermBadge`](badge.md) for a small number beside a name.

## How it is made

`TermCounter(…)`

- `required num value`: The number.
- `String Function(num)? format`: Writes the number, with a unit for example; null writes it as Dart does.
- `TextStyle? textStyle`: The text style, over the `DefaultTextStyle`.

Used with it: [`TermButton`](button.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
              TermCounter(value: tickets),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              TermCounter(value: tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              TermButton(
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                label: const Text('Fewer'),
              ),
              TermButton.filled(
                onPressed: () => setState(() => tickets++),
                label: const Text('More'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
