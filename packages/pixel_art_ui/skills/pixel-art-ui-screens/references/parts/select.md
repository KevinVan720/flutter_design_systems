# Select: `PixelSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`PixelRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`PixelCombobox`](combobox.md) for a list long enough to search.
- [`PixelTagInput`](multi-select.md) for several answers.

## How it is made

`PixelSelect<T>(…)`

- `required List<PixelSelectItem<T>> items`: The choices.
- `required T? value`: The chosen value; null shows hintText.
- `required ValueChanged<T>? onChanged`: Called with a new choice; null turns the select off.
- `String? labelText`: The words over the well.
- `String? hintText`: The words in the well when nothing is chosen.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `bool required = false`: Whether a choice is required: a star after the label, and said.
- `FocusNode? focusNode`: Its focus node.
- `WidgetStatesController? statesController`: The field's states, to read them or hold one on.
- `PixelStyle? menuStyle`: Overrides, over `PixelThemeData.menuStyle`, for the menu's window (`backgroundColor`, or a whole `PixelStyleSlots.ramp`; `sideColor` its frame) and each row in its states (`foregroundColor` the words, `overlayColor` the lit row's face).

## Its pieces

`PixelSelectItem<T>(…)`

- `required T value`: The value chosen.
- `required String label`: Its words.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            PixelSelectItem(value: 'A4', label: 'A4'),
            PixelSelectItem(value: 'A5', label: 'A5'),
            PixelSelectItem(value: 'Letter', label: 'Letter'),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const PixelGapY(6),
        PixelText('Print on $paper'),
      ],
    ),
  );
}
```
