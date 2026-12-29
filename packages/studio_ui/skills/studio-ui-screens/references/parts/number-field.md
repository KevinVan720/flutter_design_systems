# Number field: `StudioStepper`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`StudioFader`](slider.md) when a rough value will do.
- [`StudioRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`StudioTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`StudioStepper(…)`

- `required int value`: Current number of copies.
- `required ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `int min = 0`: Smallest quantity allowed.
- `int max = 99`: Largest quantity allowed.
- `int step = 1`: How much a key steps.
- `String? semanticLabel`: Identifies the quantity being adjusted.
- `String Function(int)? format`: How the count reads (`'$value min'`); the figure in the reader's digits when null.
- `String? decreaseLabel`: The take-away key's name; when null, the localized `StudioLocalizations.stepperDecreaseLabel` ("Fewer").
- `String? increaseLabel`: The add key's name; when null, the localized `StudioLocalizations.stepperIncreaseLabel` ("More").
- `String? errorText`: What is wrong, under the stepper beside a lit lamp, as under a text field; the readout's rim lights in the danger colour and the count is heard as invalid.
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the stepper invalid.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioStepper(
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
