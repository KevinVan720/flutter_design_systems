# Radio group: `SketchRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`SketchSelect`](select.md) for a longer list.
- [`SketchCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`SketchSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`SketchRadioGroup<T>(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The chosen one, or null.
- `required String Function(T) labelOf`: Each option's label.
- `required ValueChanged<T>? onChanged`: Called with a new choice; null turns the group off.
- `bool Function(T)? isEnabled`: Whether one option can be chosen; all can when null.
- `Axis direction = Axis.vertical`: Down the page or along a row.
- `String? semanticLabel`: What a screen reader calls the group.
- `Widget? Function(T)? secondaryOf`: What shows after an option's text, as `RadioListTile.secondary` does (a palette's `SketchPaletteSwatch`); null, or a null return, shows nothing.
- `String? errorText`: What is wrong, under the group as under a text field; every circle is drawn in the danger colour, twice, and each radio is heard as invalid.
- `Widget? error`: What is wrong, under the group, in place of `errorText`; given, the group is wrong.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchRadioGroup<String>(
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
