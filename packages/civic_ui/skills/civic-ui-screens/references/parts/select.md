# Select: `CivicSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`CivicRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`CivicCombobox`](combobox.md) for a list long enough to search.
- [`CivicMultiSelect`](multi-select.md) for several answers.

## How it is made

`CivicSelect<T>(…)`

- `required T? value`: Currently committed paper size.
- `required ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `required List<CivicSelectItem<T>> items`: Paper sizes in menu order.
- `String? labelText`: Visible name of the selection field.
- `String? helperText`: The help text under it.
- `String? errorText`: What to fix; null while the answer is fine.
- `Widget? label`: The label as a widget, in place of `labelText`: a `Text` is set as the label's words are, and a screen reader hears its text.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: it puts the field in error.
- `Widget? hint`: What stands in the empty box as a widget, in place of `hintText`.
- `String? hintText`: Shown while nothing is chosen.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`CivicSelectItem<T>(…)`

- `required T value`: What choosing it gives the select.
- `required String label`: Its text.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            CivicSelectItem(value: 'A4', label: 'A4'),
            CivicSelectItem(value: 'A5', label: 'A5'),
            CivicSelectItem(value: 'Letter', label: 'Letter'),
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
