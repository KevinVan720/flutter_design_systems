# Number field: `PixelNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`PixelSlider`](slider.md) when a rough value will do.
- [`PixelRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`PixelTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`PixelNumberField(…)`

- `required double? value`: The number; null when empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or null when cleared; null turns the field off.
- `double? min`: The least it may be.
- `double? max`: The most it may be.
- `double step = 1`: What the minus and plus keys move it by.
- `double? pageStep`: What Page Up and Page Down move by; null, ten steps.
- `int? fractionDigits`: The decimals a typed number keeps; null, as many as `step` has.
- `TextEditingController? controller`: The words the well edits; null, its own.
- `FocusNode? focusNode`: The well's focus node.
- `bool autofocus = false`: Whether it takes focus when it first appears.
- `String? labelText`: The words over the well.
- `String? hintText`: The words in an empty well.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `String? semanticLabel`: Its name, for a screen reader, when there is no labelText.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a value ("3 copies"); null, the figure.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  int copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelNumberField(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const PixelGapY(6),
        PixelText('Copies: $copies'),
      ],
    ),
  );
}
```
