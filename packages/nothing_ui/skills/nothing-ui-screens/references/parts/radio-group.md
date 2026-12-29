# Radio group: `NothingRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`NothingSelect`](select.md) for a longer list.
- [`NothingCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`NothingSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`NothingRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The chosen option.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the chosen option. Null disables the group.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds what stands beside a circle, instead of the words of `labelOf`.
- `bool Function(T)? isEnabled`: Decides which options can be chosen.
- `Axis direction = Axis.vertical`: Whether the options are in a column, or in a row that wraps.
- `String? legendText`: The question above the options.
- `String? helperText`: Help under the options.
- `String? errorText`: An error message under the options.
- `String? semanticLabel`: The name of the group for a screen reader, when there is no `legendText`.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingRadioGroup<String>(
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
