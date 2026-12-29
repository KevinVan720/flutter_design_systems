# Select: `RetroDesktopSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`RetroDesktopRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`RetroDesktopCombobox`](combobox.md) for a list long enough to search.

## How it is made

`RetroDesktopSelect<T>(…)`

- `required List<RetroDesktopOption<T>> options`: Paper sizes in menu order.
- `T? value`: Currently committed paper size.
- `ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? labelText`: Visible name of the selection field.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? prompt`: The text displayed before a value is selected.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `prompt`.
- `String? helperText`: Supporting text shown below the input.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: The validation error, when the value needs attention.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`RetroDesktopOption<T>(value, label, …)`

- `T value`: The current value to display or edit.
- `String label`: The visible or accessible name of this part.
- `Widget? icon`: The glyph shown with the content.
- `bool enabled = true`: Whether the part accepts user interaction.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});

  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  String paper = 'A4';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSelect<String>(
            labelText: 'Paper size',
            value: paper,
            options: const [
              RetroDesktopOption('A4', 'A4'),
              RetroDesktopOption('A5', 'A5'),
              RetroDesktopOption('Letter', 'Letter'),
            ],
            onChanged: (value) => setState(() => paper = value),
          ),
          const SizedBox(height: 12),
          Text('Print on $paper'),
        ],
      ),
    ),
  );
}
```
