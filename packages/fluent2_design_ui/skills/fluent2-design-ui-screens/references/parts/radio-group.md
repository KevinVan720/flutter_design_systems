# Radio group: `Fluent2RadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`Fluent2Select`](select.md) for a longer list.
- [`Fluent2CheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`Fluent2SegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`Fluent2RadioGroup<T>(…)`

- `required List<Fluent2Radio<T>> options`: Pickup and Courier in reading order.
- `required T? value`: The single chosen delivery method.
- `required ValueChanged<T>? onChanged`: Updates the confirmation when another method is chosen.
- `Widget? label`: Names the choice the group represents.
- `Fluent2RadioLayout layout = Fluent2RadioLayout.vertical`: How the options are laid out.
- `bool invalid = false`: Whether the circles are red for an error.

## Its pieces

`Fluent2Radio<T>(value, label, …)`

- `T value`: The value it stands for.
- `Widget label`: The label.
- `Widget? secondary`: Shown after the label, such as a colour sample.
- `bool enabled = true`: Whether it can be selected.

`Fluent2RadioLayout`: `vertical`, `horizontal`, `horizontalStacked`

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2RadioGroup<String>(
          label: Text('Delivery method'),
          value: delivery,
          options: const [
            Fluent2Radio('Pickup', Text('Pickup')),
            Fluent2Radio('Courier', Text('Courier')),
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
