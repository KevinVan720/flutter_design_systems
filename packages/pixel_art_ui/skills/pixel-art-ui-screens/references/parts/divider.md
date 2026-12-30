# Divider: `PixelDivider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`PixelSectionHeader`](section-header.md) for a break that needs a name.
- [`PixelCard`](card.md) for a part that stands by itself.

## How it is made

`PixelDivider(…)`

- `int indent = 0`: The space before the line, in art pixels.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        const PixelGapY(6),
        const PixelDivider(),
        const PixelGapY(6),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const PixelGapY(6),
        PixelButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}
```
