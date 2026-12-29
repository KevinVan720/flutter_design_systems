# Number field: `ComicNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`ComicSlider`](slider.md) when a rough value will do.
- [`ComicRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`ComicTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`ComicNumberField(…)`

- `required int value`: Current number of copies.
- `ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `String? errorText`: What is wrong, under the stepper, as a text field shows it: its stepper takes the danger ink and says it is invalid.
- `int? min`: Smallest quantity allowed.
- `int? max`: Largest quantity allowed.
- `int step = 1`: How far one press moves the count.
- `String Function(int)? format`: Writes the count; null: the number in the reader's digits.
- `String? unit`: Identifies the quantity being adjusted.
- `String? helperText`: Secondary explanatory text.
- `String? lessLabel`: Overrides the localized decrease label.
- `String? moreLabel`: Overrides the localized increase label.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicNumberField(
          unit: 'Copies',
          min: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}
```
