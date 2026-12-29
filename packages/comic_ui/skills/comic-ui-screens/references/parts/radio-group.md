# Radio group: `ComicRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`ComicSelect`](select.md) for a longer list.
- [`ComicCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`ComicSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`ComicRadioGroup<T>(…)`

- `required String labelText`: Names the choice the group represents.
- `required List<ComicRadio<T>> options`: Pickup and Courier in reading order.
- `T? groupValue`: The single chosen delivery method.
- `ValueChanged<T>? onChanged`: Updates the confirmation when another method is chosen.
- `String? errorText`: What is wrong, under the options, as a text field shows it: its options takes the danger ink and says it is invalid.

## Its pieces

`ComicRadio<T>(value, label, …)`

- `T value`: Its returned value.
- `String label`: Its name and optional explanation.
- `Widget? noteWidget`: The note as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `String? note`: The explanation below the name.
- `Widget? leading`: A picture of the choice between its mark and its name: a palette's swatches.
- `bool enabled = true`: Whether this option can be selected.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicRadioGroup<String>(
          labelText: 'Delivery method',
          groupValue: delivery,
          options: const [
            ComicRadio('Pickup', 'Pickup'),
            ComicRadio('Courier', 'Courier'),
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
