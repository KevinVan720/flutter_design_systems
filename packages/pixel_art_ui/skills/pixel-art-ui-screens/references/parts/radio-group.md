# Radio group: `PixelRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`PixelSelect`](select.md) for a longer list.
- [`PixelCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`PixelSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`PixelRadioGroup<T>(…)`

- `required List<T> options`: The choices.
- `required T? groupValue`: The chosen one.
- `required String Function(T) labelOf`: A choice's words: its row's label, and its name to a screen reader.
- `required ValueChanged<T>? onChanged`: Called with a new choice; null turns the group off.
- `Widget Function(BuildContext, T)? itemBuilder`: A choice's words as a widget, in place of `labelOf`'s `Text`, set in the row's type.
- `bool Function(T)? isEnabled`: Whether a choice can be chosen; the arrows pass over one that can't.
- `Axis direction = Axis.vertical`: A column of choices, or a row that wraps.
- `String? semanticLabel`: The group's name, for a screen reader; here the field's label names it.
- `String? errorText`: What is wrong, under the choices; every gem shows the error.

Used with it: [`PixelField`](rows-and-forms.md), [`PixelGapY`](page.md).

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        // The field's label names the group.
        PixelField(
          labelText: 'Delivery method',
          child: PixelRadioGroup<String>(
            options: const ['Pickup', 'Courier'],
            groupValue: delivery,
            labelOf: (name) => name,
            onChanged: (value) => setState(() => delivery = value),
          ),
        ),
        const PixelGapY(6),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
