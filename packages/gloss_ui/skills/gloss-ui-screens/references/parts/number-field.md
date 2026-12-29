# Number field: `GlossStepper`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`GlossSlider`](slider.md) when a rough value will do.
- [`GlossRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`GlossTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`GlossStepper(…)`

- `String? errorText`: What is wrong with the count, said and drawn under it in the danger colour, its well holding the ruby gel as a wrong field's does; null when nothing is.
- `required int value`: Current number of copies.
- `required ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `int min = 0`: Smallest quantity allowed.
- `int max = 99`: Largest quantity allowed.
- `int step = 1`: How far one press moves it.
- `String? semanticLabel`: Identifies the quantity being adjusted.
- `String Function(int)? format`: How the count reads in the window (`4 servings`); its number alone when null.
- `FocusNode? focusNode`

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossStepper(
          semanticLabel: 'Copies',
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
