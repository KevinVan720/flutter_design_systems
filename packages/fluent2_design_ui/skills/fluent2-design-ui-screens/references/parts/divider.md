# Divider: `Fluent2Divider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`Fluent2SectionHeader`](section-header.md) for a break that needs a name.
- [`Fluent2Card`](card.md) for a part that stands by itself.

## How it is made

`Fluent2Divider(…)`

- `Widget? label`: The text in the line (an "or", a day).
- `bool vertical = false`: Whether it runs up and down rather than across.
- `Fluent2DividerAlign align = Fluent2DividerAlign.center`: Positions the label along the divider.
- `Fluent2DividerAppearance appearance = Fluent2DividerAppearance.standard`: Selects the component’s visual treatment.
- `bool inset = false`: Keeps 12 off the line's two ends.

## Its pieces

`Fluent2DividerAlign`: `start`, `center`, `end`

`Fluent2DividerAppearance`: `standard`, `subtle`, `brand`, `strong`

Used with it: [`Fluent2Button`](button.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        const Fluent2Divider(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}
```
