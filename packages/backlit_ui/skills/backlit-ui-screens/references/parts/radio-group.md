# Radio group: `BacklitRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`BacklitSelect`](select.md) for a longer list.
- [`BacklitCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`BacklitSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`BacklitRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The option chosen.
- `required String Function(T) labelOf`: An option's words.
- `required ValueChanged<T>? onChanged`: Called with the option chosen; null turns the group off.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds what stands beside an option’s radio, in place of its words.
- `bool Function(T)? isEnabled`: Whether an option can be chosen.
- `Axis direction = Axis.vertical`: Whether the radios stand in a column or wrap along a row.
- `String? legendText`: The question, above the radios.
- `String? helperText`: A line of help under them.
- `String? errorText`: What is wrong, under them.
- `String? semanticLabel`: What a screen reader calls the group when there is no `legendText`.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitRadioGroup<String>(
          legendText: 'Delivery method',
          options: const ['Pickup', 'Courier'],
          groupValue: delivery,
          labelOf: (name) => name,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
