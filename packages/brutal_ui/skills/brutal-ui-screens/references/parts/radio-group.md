# Radio group: `BrutalRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`BrutalSelect`](select.md) for a longer list.
- [`BrutalCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`BrutalSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`BrutalRadio<T>(…)`

- `required T value`: Value represented by this radio.
- `T? groupValue`: Value currently shared by the group.
- `ValueChanged<T?>? onChanged`: Updates the current delivery method.
- `bool? enabled`: Whether it can be selected; null means yes in a `RadioGroup`, and outside of one when `onChanged` is set.
- `String? semanticLabel`: Spoken name of this option.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String? delivery = 'Pickup';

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
                      BrutalRadio<String>(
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
