# Select: `GlossSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`GlossRadio`](radio-group.md) for a few answers that can all be in view.
- [`GlossCombobox`](combobox.md) for a list long enough to search.
- [`GlossTagInput`](multi-select.md) for several answers.

## How it is made

`GlossSelect<T>(…)`

- `required List<GlossSelectItem<T>> items`: Paper sizes in menu order.
- `required T? value`: Currently committed paper size.
- `required ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `Widget? label`: Custom label content.
- `String? labelText`: Visible name of the selection field.
- `Widget? hint`: Custom hint content.
- `String? hintText`: What the field says while nothing is chosen.
- `Widget? helper`: Custom helper content.
- `String? helperText`: Help under the field.
- `Widget? error`: Custom error content.
- `String? errorText`: What is wrong, under the field in ruby.
- `FocusNode? focusNode`

## Its pieces

`GlossSelectItem<T>(…)`

- `required T value`: The value it stands for.
- `required Widget label`: Its text.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `Widget? leading`: Optional glyph beside this option.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            GlossSelectItem(value: 'A4', label: Text('A4')),
            GlossSelectItem(value: 'A5', label: Text('A5')),
            GlossSelectItem(value: 'Letter', label: Text('Letter')),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}
```
