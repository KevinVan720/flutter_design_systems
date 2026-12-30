# Number field: `AntInputNumber`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`AntSlider`](slider.md) when a rough value will do.
- [`AntRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`AntInput`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`AntInputNumber(…)`

- `required double? value`: The number; empty when null.
- `required ValueChanged<double?>? onChanged`: Called with the number as it is taken, null for none; null turns the field off.
- `double? min`: The least it takes.
- `double? max`: The most it takes.
- `double step = 1`: How much one press or an arrow key changes it.
- `double? pageStep`: How much Page Up and Page Down change it; ten steps when null.
- `int? fractionDigits`: How many digits stand after the point; as many as the `step` has when null.
- `Widget? prefix`: What stands before the number and is not part of it, such as a currency.
- `Widget? suffix`: What stands after it: a unit.
- `AntNumberControls controls = AntNumberControls.arrows`: What steps it on a computer.
- `AntSize? size`: The size; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.
- `String? labelText`: Its name, over it.
- `String? hintText`: What stands in it while it is empty.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it must be filled in.
- `String? semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.
- `String Function(double)? semanticFormatterCallback`: Writes the number for a screen reader, such as "12 hours".
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntNumberControls`: `arrows`, `sides`, `none`

`AntSize`: `small`, `middle`, `large`

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntInputNumber(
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
