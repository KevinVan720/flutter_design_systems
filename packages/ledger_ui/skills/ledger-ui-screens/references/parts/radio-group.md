# Radio group: `LedgerRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`LedgerSelect`](select.md) for a longer list.
- [`LedgerCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`LedgerSegmentedControl`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`LedgerRadio<T>(…)`

- `required T value`: Value represented by this radio.
- `T? groupValue`: Value currently shared by the group.
- `ValueChanged<T?>? onChanged`: Updates the current delivery method.
- `bool? enabled`: Whether it can be chosen; null: under a RadioGroup it can, alone while `onChanged` is set.
- `bool toggleable = false`: Whether a press on the chosen one clears the choice.
- `Widget? label`: Spoken name of this option.
- `String? semanticLabel`: The spoken name, when the text is not it (or there are none).
- `FocusNode? focusNode`: The radio's focus; never disposed when given.
- `bool autofocus = false`
- `Widget? leading`: Drawn between the ring and the text, 12 from each: what the text names, seen (a palette's colour, an account's mark).
- `bool isError = false`: Whether the choice is wrong, as `LedgerCheckbox.isError`: its ring and its dot in the danger red, and a screen reader hears it as invalid.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
                  LedgerRadio<String>(
                    value: name,
                    groupValue: delivery,
                    label: Text(name),
                    onChanged: (value) => setState(() => delivery = value),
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
