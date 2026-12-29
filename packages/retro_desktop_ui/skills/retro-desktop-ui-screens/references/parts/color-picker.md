# Color picker: `RetroDesktopColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`RetroDesktopRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`RetroDesktopColorPicker(…)`

- `RawColorController? controller`: Owns the selected colour and notifies listeners when it changes.
- `Color? value`: The colour shown when no `controller` is handed in; a new value moves the picker to it.
- `ValueChanged<Color>? onChanged`: Called with the colour each time it changes: the user's picks, and with a `controller`, any change made to it.
- `bool showAlpha = false`: Includes a control for opacity.
- `double areaHeight = 160`: The shade field's height.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a colour

Change the hue and then adjust the colour. The hexadecimal readout shows the red, green and blue channels of the new colour.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopColorPicker(controller: color),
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
    ),
  );
}
```
