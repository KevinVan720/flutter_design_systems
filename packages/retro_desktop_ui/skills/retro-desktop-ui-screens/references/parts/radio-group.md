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
- `Widget? label`: A widget in place of `labelText`.
- `required List<RetroDesktopRadio<T>> options`: Pickup and Courier in reading order.
- `T? value`: The single chosen delivery method.
- `ValueChanged<T>? onChanged`: Updates the confirmation when another method is chosen.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `bool showLabel = true`: Whether the label is shown; a screen reader reads it always.

## Its pieces

`RetroDesktopRadio<T>(value, label, …)`

- `T value`: Its value.
- `String label`: Its label.
- `String? subtitle`: The text below its label.
- `Widget? secondary`: What is after its label, such as the colours of a theme.
- `bool enabled = true`: Whether it can be chosen.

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
