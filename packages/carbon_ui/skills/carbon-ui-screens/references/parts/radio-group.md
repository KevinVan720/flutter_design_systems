# Radio group: `CarbonRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`CarbonSelect`](select.md) for a longer list.
- [`CarbonCheckboxOptions`](checkbox-group.md) when several answers can be chosen.
- [`CarbonSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`CarbonRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The chosen one, or null.
- `required String Function(T) labelOf`: Each option's label.
- `required ValueChanged<T>? onChanged`: Called with a new choice; null turns the group off.
- `bool Function(T)? isEnabled`: Whether one option can be chosen; all can when null.
- `Axis direction = Axis.vertical`: Down the page or along a row.
- `String? semanticLabel`: What a screen reader calls the group.
- `Widget? Function(T)? secondaryOf`: What shows after an option's label, as `RadioListTile.secondary` does (a palette's `CarbonPaletteSwatch`); null, or a null return, shows nothing. It only shows: a screen reader hears the text.
- `String? legendText`: What the group is, over it (Carbon's `legendText`), 8 over the radios.
- `String? helperText`: Help 6 under it.
- `String? errorText`: What is wrong, 6 under it in `text-error`, in place of `helperText`.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonRadioGroup<String>(
          semanticLabel: 'Delivery method',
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
