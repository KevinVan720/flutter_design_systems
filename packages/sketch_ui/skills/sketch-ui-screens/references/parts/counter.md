# Counter: `SketchCounter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`SketchStat`](stat-tile.md) for a figure with its name and its change over time.
- [`SketchBadge`](badge.md) for a small number beside a name.

## How it is made

`SketchCounter(…)`

- `required num value`: The number.
- `String Function(num)? format`: Writes the number, such as with a unit and in the user's language; null writes it as Dart does.
- `TextStyle? textStyle`: The style of the digits, over the `DefaultTextStyle`.
- `Duration stagger = Duration.zero`: How much later each digit changes than the one before it; zero changes all at once.

Used with it: [`SketchButton`](button.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
              SketchCounter(value: tickets),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              SketchCounter(value: tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              SketchButton(
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                child: const Text('Fewer'),
              ),
              SketchButton.primary(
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
