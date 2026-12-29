# Radio group: `WeRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`WeSelect`](select.md) for a longer list.
- [`WeCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`WeSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`WeRadioGroup<T>(…)`

- `required List<T> options`: The choices, in order.
- `required T? groupValue`: The one chosen.
- `required String Function(T) labelOf`: Each choice's words.
- `required ValueChanged<T>? onChanged`: Called with the choice made; null turns the group off.
- `Widget Function(BuildContext, T)? itemBuilder`: Draws a choice's words in place of `labelOf`'s.
- `bool Function(T)? isEnabled`: Whether a choice can be made; all can when null.
- `Axis direction = Axis.vertical`: Down the page, or along it.
- `String? legendText`: The group's name over it.
- `String? helperText`: A line under it.
- `String? errorText`: What is wrong, under it in place of `helperText`.
- `String? semanticLabel`: What a screen reader calls it; `legendText` when null.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WeRadioGroup<String>(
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
