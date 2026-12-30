# Divider: `ExpressiveDivider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`ExpressiveSectionHeader`](section-header.md) for a break that needs a name.
- [`ExpressiveCard`](card.md) for a part that stands by itself.

## How it is made

`ExpressiveDivider(…)`

- `ExpressiveDividerInset inset = ExpressiveDividerInset.none`: Whether it keeps a space at its ends.
- `bool vertical = false`: Whether it goes down and not across.

## Its pieces

`ExpressiveDividerInset`: `none`, `start`, `both`

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        const ExpressiveDivider(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        ExpressiveOutlinedButton(
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
          onPressed: () => setState(() => delivery = !delivery),
        ),
      ],
    ),
  );
}
```
