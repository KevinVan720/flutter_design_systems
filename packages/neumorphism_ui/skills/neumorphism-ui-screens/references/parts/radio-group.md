# Radio group: `NeumorphicRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`NeumorphicSelect`](select.md) for a longer list.
- [`NeumorphicCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`NeumorphicSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`NeumorphicRadioGroup<T>(…)`

- `required String semanticLabel`: Names the choice the group represents.
- `required List<NeumorphicRadio<T>> options`: Pickup and Courier in reading order.
- `T? value`: The single chosen delivery method.
- `ValueChanged<T>? onChanged`: Updates the confirmation when another method is chosen.
- `String? errorText`: What is wrong, said under the options as a field says it: the look's error mark leads the words, each option's socket takes the look's ink on its rim, and a screen reader hears each as invalid.

## Its pieces

`NeumorphicRadio<T>(value, …)`

- `T value`: The stable value represented by this option.
- `required Widget label`: The text identifying this item or control.
- `Widget? note`: Supporting text displayed with the primary content.
- `Widget? trailingText`: A figure at the end of the label's line, on its baseline: a price.
- `Widget? suffix`: What follows the text, right beside them at any width, as an input's suffix follows its text: a palette's swatches, so they read as that palette's colours.
- `bool enabled = true`: Whether the control accepts user interaction.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicRadioGroup<String>(
          semanticLabel: 'Delivery method',
          value: delivery,
          options: const [
            NeumorphicRadio('Pickup', label: Text('Pickup')),
            NeumorphicRadio('Courier', label: Text('Courier')),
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
