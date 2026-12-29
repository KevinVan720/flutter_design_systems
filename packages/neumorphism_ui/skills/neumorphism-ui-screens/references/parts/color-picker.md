# Color picker: `NeumorphicColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`NeumorphicRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`NeumorphicColorPicker(…)`

- `RawColorController? controller`: Owns the selected colour and notifies listeners when it changes.
- `Color initialColor = const Color(0xFF000000)`: The colour the picker's own controller starts on, without a `controller`; later changes are not read.
- `ValueChanged<Color>? onChanged`: Called with the colour each time it changes.
- `bool showAlpha = false`: Includes a control for opacity.
- `Widget? label`: The picker's heading, drawn in place of `labelText`'s text.
- `String? labelText`: The picker's heading text.

## Choose a colour

Change the hue and then adjust the colour. The hexadecimal readout shows the red, green and blue channels of the new colour.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  final color = RawColorController(const Color(0xff32628c));
  @override
  void dispose() {
    color.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeumorphicColorPicker(controller: color),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: color,
            builder: (context, _) => Text(
              "Colour: #${(color.color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}",
            ),
          ),
        ],
      ),
    ),
  );
}
```
