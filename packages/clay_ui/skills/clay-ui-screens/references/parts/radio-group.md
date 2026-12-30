# Radio group: `ClayRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`ClaySelect`](select.md) for a longer list.
- [`ClayCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`ClaySegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`ClayRadio<T>(…)`

- `required T value`: The value this radio represents.
- `T? groupValue`: The group's choice, outside a RadioGroup; this radio is chosen when it equals value.
- `ValueChanged<T>? onChanged`: Called with value when chosen, outside a RadioGroup; inside one, the group hears it.
- `bool? enabled`: Whether it can be chosen; null allows it if there is an `onChanged` or a `RadioGroup`.
- `String? semanticLabel`: What a screen reader calls it, when no label beside it says.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:clay_ui/clay_ui.dart';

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
                      ClayRadio<String>(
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
