# Divider: `MinimalDivider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`MinimalSectionHeader`](section-header.md) for a break that needs a name.
- [`MinimalCard`](card.md) for a part that stands by itself.

## How it is made

`MinimalDivider(…)`

- `Widget? label`: The text in the middle of the line.
- `double indent = 0`: The space before the line, or above a vertical one.
- `double endIndent = 0`: The space after the line, or below a vertical one.
- `double? space`: Its height with the space around the line, or its width when it is vertical; null uses the style's size, or 16.

`MinimalDivider.vertical(…)`: A line from top to bottom, for a row of controls. Without `label`.

Used with it: [`MinimalButton`](button.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        const SizedBox(height: 12),
        const MinimalDivider(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        MinimalButton(
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
          onPressed: () => setState(() => delivery = !delivery),
        ),
      ],
    ),
  );
}
```
