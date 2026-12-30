# Divider: `HologramDivider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`HologramSectionHeader`](section-header.md) for a break that needs a name.
- [`HologramCard`](card.md) for a part that stands by itself.

## How it is made

`HologramDivider(…)`

- `double space = 16`: The space it takes, with the line in the middle.
- `double indent = 0`: The space before the line at the start, or at the top of a vertical one.
- `double endIndent = 0`: The space after the line at the end, or at the bottom of a vertical one.

`HologramDivider.vertical(…)`: A line down.

Used with it: [`HologramButton`](button.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SplitReceipt extends StatefulWidget {
  const SplitReceipt({super.key});

  @override
  State<SplitReceipt> createState() => _SplitReceiptState();
}

class _SplitReceiptState extends State<SplitReceipt> {
  bool delivery = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Subtotal £12'),
        if (delivery) const Text('Delivery £3'),
        const HologramDivider(),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}
```
