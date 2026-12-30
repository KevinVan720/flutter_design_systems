# Radio group: `CyberdeckRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`CyberdeckSelect`](select.md) for a longer list.
- [`CyberdeckCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`CyberdeckSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`CyberdeckRadioGroup<T>(…)`

- `required List<T> options`: The choices.
- `required T? groupValue`: The chosen one.
- `required String Function(T) labelOf`: A choice's label.
- `required ValueChanged<T>? onChanged`: Called with a new choice; null turns the group off.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds what is beside the radio button; null shows the `labelOf` text.
- `bool Function(T)? isEnabled`: Whether a choice can be chosen.
- `Widget? Function(T)? secondaryOf`: What is after the label of an option, such as a `CyberdeckPaletteSwatch`; null for nothing.
- `Axis direction = Axis.vertical`: A column of choices, or a row that wraps.
- `String? semanticLabel`: The group's name, for a screen reader.
- `String? errorText`: The error text under it.

## Its pieces

`CyberdeckFieldLabel(label, …)`

- `Widget label`: The label.
- `bool enabled = true`: Whether the field can be used.
- `bool isError = false`: Whether the field has an error.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The group already announces its name.
        const ExcludeSemantics(
          child: CyberdeckFieldLabel(Text('Delivery method')),
        ),
        CyberdeckRadioGroup<String>(
          semanticLabel: 'Delivery method',
          options: const ['Pickup', 'Courier'],
          groupValue: delivery,
          labelOf: (name) => name,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
```
