# Counter: `StudioCounter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`StudioStat`](stat-tile.md) for a figure with its name and its change over time.
- [`StudioBadge`](badge.md) for a small number beside a name.

## How it is made

`StudioCounter(…)`

- `required num value`: The number.
- `String Function(num)? format`: Writes the number, as with a unit and in the user's language; null writes it as Dart does.
- `Duration stagger = Duration.zero`: How much later each digit begins than the one before it; zero moves all at once.
- `TextStyle? textStyle`: The style of the digits, over the `DefaultTextStyle`.

Used with it: [`StudioButton`](button.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:studio_ui/studio_ui.dart';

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
              StudioCounter(value: tickets),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              StudioCounter(value: tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              StudioButton(
                const Text('Fewer'),
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
              ),
              StudioButton.lit(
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
