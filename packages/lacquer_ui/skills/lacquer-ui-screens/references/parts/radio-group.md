# Radio group: `LacquerRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`LacquerSelect`](select.md) for a longer list.
- [`LacquerCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`LacquerSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`LacquerRadio<T>(…)`

- `required T value`: What it chooses.
- `required T? groupValue`: What the set has chosen.
- `required ValueChanged<T>? onChanged`: Called with `value` when chosen; null turns it off.
- `String? semanticLabel`: Its name, for a screen reader.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool isError = false`: Whether the choice is wrong, as `LacquerCheckbox.isError`: its bezel turns to the danger lacquer and a screen reader hears it as invalid.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
                      LacquerRadio<String>(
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
