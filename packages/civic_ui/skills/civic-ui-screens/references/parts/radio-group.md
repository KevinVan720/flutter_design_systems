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
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `bool isPageHeading = false`: Whether the label is the heading of the page, for a page with one question.
- `bool isQuestion = false`: Whether the label is larger, for a question that isn't one of several fields in a form.

## Its pieces

`CivicRadio<T>(…)`

- `required T value`: The value it stands for, different for each button of a group.
- `required String labelText`: The label.
- `String? helperText`: The help text under the label.
- `bool enabled = true`: Whether it can be selected.
- `bool toggleable = false`: Whether a press on the selected button selects nothing.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `Widget? leading`: Something before the label, such as a flag or a `CivicPaletteSwatch`.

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
