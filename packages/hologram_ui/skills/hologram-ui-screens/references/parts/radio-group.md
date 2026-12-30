# Radio group: `HologramRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`HologramSelect`](select.md) for a longer list.
- [`HologramCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`HologramSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`HologramRadioGroup<T>(…)`

- `required List<HologramRadioOption<T>> options`: The options: `HologramRadioOption`s, each a value and its words.
- `required T? groupValue`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the value chosen; null turns them all off.
- `Axis direction = Axis.vertical`: Down a column or along a row.
- `String? semanticLabel`: The question, for a screen reader.
- `bool isError = false`: Whether the group is in error.

## Its pieces

`HologramRadioOption<T>(…)`

- `required T value`: The value to choose.
- `required String label`: The text beside the radio button.
- `bool enabled = true`: Whether it can be chosen.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The group already says its name.
        ExcludeSemantics(
          child: Text(
            'Delivery method',
            style: HologramTheme.of(context).textTheme.label,
          ),
        ),
        const SizedBox(height: 8),
        HologramRadioGroup<String>(
          semanticLabel: 'Delivery method',
          options: const [
            HologramRadioOption(value: 'Pickup', label: 'Pickup'),
            HologramRadioOption(value: 'Courier', label: 'Courier'),
          ],
          groupValue: delivery,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
