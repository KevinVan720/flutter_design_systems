# Number field: `HologramNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`HologramSlider`](slider.md) when a rough value will do.
- [`HologramRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`HologramTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`HologramNumberField(…)`

- `required double? value`: The number; null when the field is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null turns the field off.
- `double? min`: The least it takes.
- `double? max`: The most it takes.
- `double step = 1`: One step of the arrow keys and the steppers.
- `double? pageStep`: One step of Page Up and Page Down.
- `int? fractionDigits`: The figures after the point it shows.
- `TextEditingController? controller`: Its words.
- `FocusNode? focusNode`: The focus node.
- `bool autofocus = false`: Whether it takes focus first.
- `String? labelText`: Its label, over it.
- `String? hintText`: Its hint, in it while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it in the danger light.
- `String? semanticLabel`: What a screen reader calls it.
- `String Function(double)? semanticFormatterCallback`: What a screen reader says for a number.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramNumberField(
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
