# Color picker: `CivicColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`CivicRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`CivicColorPicker(…)`

- `Color? value`: The colour shown where no `controller` holds it; null starts at black.
- `ValueChanged<Color>? onChanged`: Told each colour picked.
- `RawColorController? controller`: Holds the colour chosen.
- `List<CivicColorSwatch> swatches = const []`: Named colours to choose from, each read by its name.
- `bool showCustom = true`: Shows the hue and shade controls and the hex code box.
- `bool showAlpha = false`: Shows a control for how see-through it is.
- `String? labelText`: Names the field.
- `String? helperText`: How to choose.
- `String? errorText`: What to fix; null while the colour is fine.
- `String? hexLabel`: Names the hex code box.

## Its pieces

`CivicColorSwatch(color, name)`

- `Color color`: The colour.
- `String name`: Its name: shown and said, since a colour alone says nothing to many.

## Choose a colour

Change the hue and then adjust the colour. The hexadecimal readout shows the red, green and blue channels of the new colour.

```dart
import 'package:civic_ui/civic_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  final color = RawColorController(const Color(0xFF1D70B8));
  @override
  void dispose() {
    color.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CivicColorPicker(labelText: 'Colour', controller: color),
        ValueListenableBuilder(
          valueListenable: color,
          builder: (context, _, _) {
            final rgb = color.color.toARGB32() & 0xFFFFFF;
            return Text(
              'Colour: #${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}',
            );
          },
        ),
      ],
    ),
  );
}
```
