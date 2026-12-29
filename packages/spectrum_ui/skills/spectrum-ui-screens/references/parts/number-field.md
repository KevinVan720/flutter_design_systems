# Number field: `SpectrumNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`SpectrumSlider`](slider.md) when a rough value will do.
- [`SpectrumRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`SpectrumTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`SpectrumNumberField(…)`

- `required double? value`: The current number. Null means the field is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number, or null when the field is cleared.
- `double? min`: The lowest number allowed.
- `double? max`: The highest number allowed.
- `double step = 1`: How far an arrow key or a button moves the number.
- `double? pageStep`: How far Page Up and Page Down move the number. By default ten steps.
- `int? fractionDigits`: The number of decimal places.
- `Widget? prefix`: What stands before the number and is not part of it, such as a currency.
- `Widget? suffix`: What stands after it: a unit.
- `bool showsStepper = true`: Whether the minus and the plus show.
- `SpectrumSize? size`: How large it is; its form's size when null, and medium outside one.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint in an empty field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The outline turns red.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: The name of the field, for a screen reader. By default the label.
- `String Function(double)? semanticFormatterCallback`: How a screen reader reads a number.
- `TextEditingController? controller`: The controller of the text. By default the field has its own.
- `FocusNode? focusNode`: The focus node of the field.
- `bool autofocus = false`: Whether it takes the focus when it appears.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumNumberField(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}
```
