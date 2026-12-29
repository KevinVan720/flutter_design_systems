# Radio group: `TermRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`TermSelect`](select.md) for a longer list.
- [`TermCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`TermToggleGroup`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`TermRadio<T>(…)`

- `required T value`: Value represented by this radio.
- `T? groupValue`: Value currently shared by the group.
- `ValueChanged<T?>? onChanged`: Updates the current delivery method.
- `bool? enabled`: Whether it can be chosen.
- `Widget? label`: Spoken name of this option.
- `String? semanticLabel`: What a screen reader calls it in place of `label`: for a control whose text stands elsewhere on the line, such as a config file's key.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `Widget? trailing`: Cells after the `label`, one cell between, outside the cursor (a palette's colour, `██` in its text colour): what the label names, seen.
- `bool isError = false`: Whether the choice shows an error (one left unmade), as `TermCheckbox.isError`: a `✗` in the danger colour after it, its brackets in that colour while it is enabled, and heard as invalid.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
                  TermRadio<String>(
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
