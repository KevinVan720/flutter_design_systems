# Number field: `RetroDesktopNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`RetroDesktopSlider`](slider.md) when a rough value will do.
- [`RetroDesktopRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`RetroDesktopTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`RetroDesktopNumberField(…)`

- `required int value`: Current number of copies.
- `ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `int min = 0`: Smallest quantity allowed.
- `int max = 100`: Largest quantity allowed.
- `int step = 1`: The amount added or subtracted by one step.
- `String unit = ''`: The unit shown beside the value.
- `String? labelText`: Identifies the quantity being adjusted.
- `String? helperText`: Supporting text shown with the main content.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: What is wrong, said under the stepper as a field says it, the warning sign leading the words; the stepper's box takes the heavier edge, and a screen reader hears it as invalid, the words as its hint.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopNumberField(
            labelText: 'Copies',
            min: 1,
            max: 9,
            value: copies,
            onChanged: (value) => setState(() => copies = value),
          ),
          const SizedBox(height: 12),
          Text('Copies: $copies'),
        ],
      ),
    ),
  );
}
```
