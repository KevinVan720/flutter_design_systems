# Number field: `BacklitNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`BacklitSlider`](slider.md) when a rough value will do.
- [`BacklitRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`BacklitTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`BacklitNumberField(…)`

- `required double? value`: The figure; null while the field is empty.
- `required ValueChanged<double?>? onChanged`: Called with each new figure, or null when the field is cleared.
- `double? min`: The lowest figure.
- `double? max`: The highest figure.
- `double step = 1`: How far a key or an arrow steps it.
- `double? pageStep`: How far Page Up and Page Down step it; ten steps when null.
- `int? fractionDigits`: The digits after the point it shows and keeps.
- `String? suffixText`: The unit after the number.
- `TextEditingController? controller`: The text, when the caller holds it.
- `FocusNode? focusNode`: Its focus.
- `bool autofocus = false`: Whether it takes focus when it appears.
- `String? labelText`: The words over it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: An error under the field, and a red line round it.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: What a screen reader calls it; `labelText` when null.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a figure.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitNumberField(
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
