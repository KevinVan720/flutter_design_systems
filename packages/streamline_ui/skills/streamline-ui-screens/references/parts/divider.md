# Divider: `StreamlineDivider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`StreamlineSectionHeader`](section-header.md) for a break that needs a name.
- [`StreamlineCard`](card.md) for a part that stands by itself.

## How it is made

`StreamlineDivider(…)`

- `double indent = 0`: The space before the line.
- `double endIndent = 0`: The space after the line.

Used with it: [`StreamlineButton`](button.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        const SizedBox(height: 8),
        const StreamlineDivider(),
        const SizedBox(height: 8),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        StreamlineButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}
```
