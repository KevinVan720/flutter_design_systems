# Divider: `SpectrumDivider`

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [`SpectrumSectionHeader`](section-header.md) for a break that needs a name.
- [`SpectrumCard`](card.md) for a part that stands by itself.

## How it is made

`SpectrumDivider(…)`

- `SpectrumDividerSize size = SpectrumDividerSize.m`: How thick it is: small, medium or large.
- `Axis direction = Axis.horizontal`: Across, or upright between things in a row.
- `SpectrumStaticColor? staticColor`: White or black, for a line on a picture or a coloured background.
- `Color? color`: The colour; the theme's grey when null.

## Its pieces

`SpectrumDividerSize`: `s`, `m`, `l`

`SpectrumStaticColor`: `white`, `black`

Used with it: [`SpectrumButton`](button.md).

## Read a receipt

Read the subtotal above the divider and the total below. Add or remove the delivery fee to change the total.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        const SpectrumDivider(),
        const SizedBox(height: 8),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        SpectrumButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}
```
