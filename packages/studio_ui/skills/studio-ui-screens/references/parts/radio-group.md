# Radio group: `StudioRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`StudioSelect`](select.md) for a longer list.
- [`StudioCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`StudioSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`StudioRadio<T>(…)`

- `required T value`: Value represented by this radio.
- `required T? groupValue`: Value currently shared by the group.
- `required ValueChanged<T>? onChanged`: Updates the current delivery method.
- `String? semanticLabel`: Spoken name of this option.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `bool isError = false`: Whether the choice is wrong: the key takes the danger light on its edge, as a checkbox's `isError` lights its box, and a screen reader hears it as invalid.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Delivery method'),
            const SizedBox(height: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final name in const ['Pickup', 'Courier'])
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      StudioRadio<String>(
                        value: name,
                        groupValue: delivery,
                        semanticLabel: name,
                        onChanged: (value) => setState(() => delivery = value),
                      ),
                      // The radio already announces this visible label.
                      ExcludeSemantics(child: Text(name)),
                    ],
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
