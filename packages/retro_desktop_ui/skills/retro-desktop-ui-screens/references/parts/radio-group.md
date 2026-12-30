# Radio group: `RetroDesktopRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`RetroDesktopSelect`](select.md) for a longer list.
- [`RetroDesktopCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`RetroDesktopSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`RetroDesktopRadioGroup<T>(…)`

- `required String labelText`: Names the choice the group represents.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `required List<RetroDesktopRadio<T>> options`: Pickup and Courier in reading order.
- `T? value`: The single chosen delivery method.
- `ValueChanged<T>? onChanged`: Updates the confirmation when another method is chosen.
- `String? errorText`: The validation error, when the value needs attention.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `bool showLabel = true`: Whether the label stands visibly with it; without, the label is its name for a screen reader alone.
- `double rowSegmentWidth = 120`: The width reserved for each segment beside other controls in a row; words that need more have it.

## Its pieces

`RetroDesktopRadio<T>(value, label, …)`

- `T value`: The current value to display or edit.
- `String label`: The visible or accessible name of this part.
- `String? subtitle`: Supporting text shown with the main content.
- `Widget? secondary`: What shows after the label, on its line, as `RadioListTile.secondary` does (a palette's swatches); null shows nothing.
- `bool enabled = true`: Whether the part accepts user interaction.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopRadioGroup<String>(
            labelText: 'Delivery method',
            value: delivery,
            options: const [
              RetroDesktopRadio('Pickup', 'Pickup'),
              RetroDesktopRadio('Courier', 'Courier'),
            ],
            onChanged: (value) => setState(() => delivery = value),
          ),
          const SizedBox(height: 12),
          Text('Delivery: $delivery'),
        ],
      ),
    ),
  );
}
```
