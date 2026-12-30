# Radio group: `CivicRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`CivicSelect`](select.md) for a longer list.
- [`CivicCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`CivicSegmentedControl`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`CivicRadioGroup<T>(…)`

- `required T? groupValue`: The single chosen delivery method.
- `required ValueChanged<T?>? onChanged`: Updates the confirmation when another method is chosen.
- `required List<Widget> children`: Pickup and Courier in reading order.
- `String? labelText`: Names the choice the group represents.
- `String? helperText`: The help text under it.
- `String? errorText`: What to fix; null while the answer is fine.
- `bool isPageHeading = false`: Whether the question is the page's heading.
- `bool isQuestion = false`: Whether the label is a question of its own on a page that asks a few (How did you hear about us?): it stands at a fieldset's legend size, as a question's does; else in the body's weight, as every field's label.

## Its pieces

`CivicRadio<T>(…)`

- `required T value`: What choosing it gives the group.
- `required String labelText`: The text.
- `String? helperText`: The help text under it.
- `bool enabled = true`: Whether it can be chosen.
- `bool toggleable = false`: Whether a press, Enter or Space on it while it is chosen clears the choice, as Flutter's `Radio.toggleable`: the group's `onChanged` hears null.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `Widget? leading`: Drawn between the circle and the text, on the middle of their first line: what the text name, seen (a palette's swatch, a country's flag).

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicRadioGroup<String>(
          labelText: 'Delivery method',
          groupValue: delivery,
          children: const [
            CivicRadio(value: 'Pickup', labelText: 'Pickup'),
            CivicRadio(value: 'Courier', labelText: 'Courier'),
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
