# Select: `ComicSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`ComicRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`ComicCombobox`](combobox.md) for a list long enough to search.
- [`ComicMultiSelect`](multi-select.md) for several answers.

## How it is made

`ComicSelect<T>(…)`

- `required List<ComicSelectOption<T>> options`: Paper sizes in menu order.
- `T? value`: Currently committed paper size.
- `ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? labelText`: Visible name of the selection field.
- `String? hintText`: Overrides the localized empty prompt.
- `String? helperText`: Supporting text under the field; `errorText` takes its place when present.
- `String? errorText`: What is wrong, in `helperText`'s place.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`ComicSelectOption<T>(value, label, …)`

- `T value`: Its returned value.
- `String label`: Its visible name.
- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `bool enabled = true`: Whether it can be selected.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            ComicSelectOption('A4', 'A4'),
            ComicSelectOption('A5', 'A5'),
            ComicSelectOption('Letter', 'Letter'),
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
