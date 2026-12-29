# Radio group: `ExpressiveRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`ExpressiveSelect`](select.md) for a longer list.
- [`ExpressiveCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`ExpressiveSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`ExpressiveRadioGroup<T>(…)`

- `required List<ExpressiveRadioOption<T>> options`: Pickup and Courier in reading order.
- `required T? value`: The single chosen delivery method.
- `ValueChanged<T>? onChanged`: Updates the confirmation when another method is chosen.
- `String? semanticLabel`: Names the choice the group represents.
- `EdgeInsetsGeometry? contentPadding`: Each row's `ExpressiveRadioRow.contentPadding`: `EdgeInsets.zero` puts each radio's ring on the group's start edge, for a group in a padded column.
- `String? errorText`: What is wrong, under the choices in the error colour, as an `ExpressiveFormField` writes it: every radio's ring takes the error colour and each choice is heard as invalid.

## Its pieces

`ExpressiveRadioOption<T>(…)`

- `required T value`: What choosing the option selects.
- `required Widget label`: The option's label.
- `Widget? supportingText`: A second line under the label.
- `Widget? leading`: A part between the radio and the label: a palette's swatch beside its name, say.
- `bool enabled = true`: Whether the option can be chosen.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveRadioGroup<String>(
          semanticLabel: 'Delivery method',
          value: delivery,
          options: const [
            ExpressiveRadioOption(value: 'Pickup', label: Text('Pickup')),
            ExpressiveRadioOption(value: 'Courier', label: Text('Courier')),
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
