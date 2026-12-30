# Divider: `AntDivider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`AntCard`](card.md) for a part that stands by itself.

## How it is made

`AntDivider(…)`

- `AntDividerAlign align = AntDividerAlign.center`: Where `child` is.
- `bool dashed = false`: Whether the line is dashed.
- `bool plain = false`: Whether `child` looks like normal text instead of a small heading, on a desktop.
- `AntSize size = AntSize.large`: The size, which sets the space above and below it on a desktop.
- `Widget? child`: The text in it.

`AntDivider.vertical(…)`: A short vertical line between two texts in a row. Without `align`, `plain`, `size`, `child`.

## Its pieces

`AntDividerAlign`: `start`, `center`, `end`

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](icon-button.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        const AntDivider(size: AntSize.small),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}
```
