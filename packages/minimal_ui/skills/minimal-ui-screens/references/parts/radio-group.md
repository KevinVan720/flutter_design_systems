# Radio group: `MinimalRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`MinimalSelect`](select.md) for a longer list.
- [`MinimalCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`MinimalSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`MinimalRadioGroup<T>(…)`

- `required List<MinimalRadioOption<T>> options`: Pickup and Courier in reading order.
- `required T? value`: The single chosen delivery method.
- `ValueChanged<T>? onChanged`: Updates the confirmation when another method is chosen.
- `Axis direction = Axis.vertical`: Options in a column (the default) or along a row.
- `String? semanticLabel`: The group's name, for a screen reader.
- `FocusNode? focusNode`: The focus of the chosen option, or of the first enabled one while none is chosen, for a caller that moves focus to the group: a `RawFormField` round it, which a failed submit focuses; null keeps the options' own.
- `String? errorText`: What is wrong, under the options in the destructive colour, as a `MinimalFormField` prints it; every circle turns destructive and each option is heard as invalid.
- `bool invalid = false`: Whether the choice is wrong with no message of its own (shadcn/ui's `aria-invalid` on each item): the circles in the destructive colour, each option heard as invalid.

## Its pieces

`MinimalRadioOption<T>(…)`

- `required T value`: The value it stands for.
- `required Widget label`: What it says.
- `Widget? subtitle`: A line under the label.
- `Widget? secondary`: What shows after the label, as `RadioListTile.secondary` does: a palette's swatches, say.
- `bool enabled = true`: False greys this option alone.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MinimalRadioGroup<String>(
          value: delivery,
          options: const [
            MinimalRadioOption(value: 'Pickup', label: Text('Pickup')),
            MinimalRadioOption(value: 'Courier', label: Text('Courier')),
          ],
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
