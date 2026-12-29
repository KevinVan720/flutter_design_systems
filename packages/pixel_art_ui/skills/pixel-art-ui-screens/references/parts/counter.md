# Counter: `PixelCounter`

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [`PixelStat`](stat-tile.md) for a figure with its name and its change over time.
- [`PixelBadge`](badge.md) for a small number beside a name.

## How it is made

`PixelCounter(…)`

- `required num value`: The number it goes to.
- `String Function(num)? format`: Writes the number, with a currency or a unit.
- `TextStyle? textStyle`: The digits' style, over the `DefaultTextStyle`.
- `Duration stagger = Duration.zero`: How long each digit that changes waits after the one before it, from the start of the number; zero: all change together.

Used with it: [`PixelButton`](button.md), [`PixelGrid`](drawn-in-pixels.md), [`PixelText`](drawn-in-pixels.md).

## Choose tickets

Add tickets and watch the two figures. Press several times quickly: the digits go on from where they are.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        spacing: PixelGrid.of(context).art(6),
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: PixelGrid.of(context).art(4),
            children: [
              const PixelText('Tickets'),
              PixelCounter(value: tickets),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: PixelGrid.of(context).art(4),
            children: [
              const PixelText('To pay'),
              PixelCounter(value: tickets * 14, format: (euros) => '€$euros'),
            ],
          ),
          Wrap(
            spacing: PixelGrid.of(context).art(6),
            runSpacing: 8,
            children: [
              PixelButton(
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                child: const Text('Fewer'),
              ),
              PixelButton.primary(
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
