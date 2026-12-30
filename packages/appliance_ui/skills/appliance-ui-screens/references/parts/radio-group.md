# Radio group: `ApplianceRadio`

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [`ApplianceSelect`](select.md) for a longer list.
- [`ApplianceCheckboxGroup`](checkbox-group.md) when several answers can be chosen.
- [`ApplianceSegmentedButton`](segmented-control.md) for a short choice that takes effect at once.

## How it is made

`ApplianceRadio<T>(…)`

- `required T value`: The value this radio represents; the enclosing RadioGroup holds the chosen one.
- `bool enabled = true`: Whether this radio can be chosen, in a group that takes presses.
- `String? semanticLabel`: Spoken name of this option.
- `FocusNode? focusNode`
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Choose a delivery method

Choose Pickup or Courier. Only one delivery method is current, and the confirmation repeats it.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
            RadioGroup<String>(
              groupValue: delivery,
              onChanged: (value) {
                if (value != null) setState(() => delivery = value);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final name in const ['Pickup', 'Courier'])
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        ApplianceRadio<String>(
                          value: name,
                          semanticLabel: name,
                        ),
                        // The radio already announces this visible label.
                        ExcludeSemantics(child: Text(name)),
                      ],
                    ),
                ],
              ),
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
