# Color picker: `SpectrumColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`SpectrumRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`SpectrumColorPicker(…)`

- `required Color value`: The current colour.
- `required ValueChanged<Color> onChanged`: Called with the new colour as it changes.
- `bool showAlpha = false`: Whether to show a strip for the opacity.
- `String? hueLabel`: The name over the slider for the hue; none when null.
- `String? alphaLabel`: The name over the slider for how clear it is; none when null.
- `String? numberLabel`: The name over the field for its number; none when null.

## Choose a colour

Change the hue and then adjust the colour. The hexadecimal readout shows the red, green and blue channels of the new colour.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color color = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      // The picker writes the chosen colour's hex beside its swatch.
      child: SpectrumColorPicker(
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}
```
