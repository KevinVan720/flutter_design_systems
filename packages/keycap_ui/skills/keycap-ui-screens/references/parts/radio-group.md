# Radio group: `KeycapRadioGroup`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`KeycapSelect`](select.md) for a longer list.
- [`KeycapCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`KeycapSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`KeycapRadioGroup<T>(…)`

- `required List<T> options`: The choices.
- `required T? groupValue`: The chosen one.
- `required String Function(T) labelOf`: A choice's label.
- `required ValueChanged<T>? onChanged`: Called with a new choice; null turns the group off.
- `Widget Function(BuildContext, T)? itemBuilder`: A choice's text as a widget, in place of `labelOf`'s `Text`: set in the row's text style.
- `bool Function(T)? isEnabled`: Whether a choice can be chosen.
- `Widget? Function(T)? secondaryOf`: What shows after a choice's text, as `RadioListTile.secondary` does (a palette's swatches); null, or null for a choice, shows nothing.
- `Axis direction = Axis.vertical`: A column of choices, or a row that wraps.
- `String? semanticLabel`: The group's name, for a screen reader.
- `String? errorText`: What is wrong, under the choices after the error glyph, as a `KeycapField` writes it: every key's edge turns to the danger text colour and each choice is heard as invalid.

## Its pieces

`KeycapFieldLabel(label, …)`

- `Widget label`: The label's text: a `Text`, or any widget laid out as given.
- `bool enabled = true`: Whether the field it names is on.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          child: KeycapFieldLabel(Text('Delivery method')),
        ),
        KeycapRadioGroup<String>(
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
