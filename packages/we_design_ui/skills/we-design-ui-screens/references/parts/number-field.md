# Number field: `WeNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`WeSlider`](slider.md) when a rough value will do.
- [`WeRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`WeTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`WeNumberField(…)`

- `required double? value`: The number; null while the field is empty.
- `required ValueChanged<double?>? onChanged`: Called with the number as it changes; null turns the field off.
- `double? min`: The least it can be.
- `double? max`: The most it can be.
- `double step = 1`: What a button and an arrow key add or take.
- `double? pageStep`: What Page Up and Page Down add or take; ten steps when null.
- `int? fractionDigits`: How many digits stand after the point; as many as `step` has when null.
- `String? suffixText`: What it counts, after the number: km, hours.
- `TextEditingController? controller`: Its text; its own when null.
- `FocusNode? focusNode`: Its focus; its own when null.
- `bool autofocus = false`: Whether it takes the focus when the page opens.
- `String? labelText`: Its name, before what is in it.
- `String? hintText`: Words in the empty field.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one.
- `String Function(double)? semanticFormatterCallback`: What a screen reader says for a number, such as "3 copies".

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeNumberField(
          labelText: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const SizedBox(height: 12),
        Text(copies == 1 ? 'One copy' : '$copies copies'),
      ],
    ),
  );
}
```
