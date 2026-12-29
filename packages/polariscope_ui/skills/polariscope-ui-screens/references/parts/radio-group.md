# Radio group: `PolariscopeRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`PolariscopeSelect`](select.md) for a longer list.
- [`PolariscopeCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`PolariscopeSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`PolariscopeRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required String Function(T) labelOf`: An option's words.
- `required T? groupValue`: The option chosen.
- `required ValueChanged<T>? onChanged`: Called with the option chosen; null turns the group off.
- `bool Function(T)? isEnabled`: Whether an option can be chosen.
- `String? legendText`: The question, above the radios.
- `String? helperText`: A line of help under them.
- `String? errorText`: What is wrong, under them.
- `bool required = false`: Whether a choice must be made (the legend says so to a screen reader).
- `Axis direction = Axis.vertical`: Whether the radios stand in a column or wrap along a row.
- `String? semanticLabel`: What a screen reader calls the group when there is no `legendText`.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeRadioGroup<String>(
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
