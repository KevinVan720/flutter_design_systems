# Select: `TermSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`TermRadio`](radio-group.md) for a few answers that can all be in view.
- [`TermCombobox`](combobox.md) for a list long enough to search.
- [`TermTagInput`](multi-select.md) for several answers.

## How it is made

`TermSelect<T>(…)`

- `required List<TermSelectItem<T>> items`: Paper sizes in menu order.
- `required T? value`: Currently committed paper size.
- `required ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? labelText`: Visible name of the selection field.
- `String? hintText`: The dim text while nothing is chosen.
- `String? helperText`: Help, cut into the bottom line.
- `String? errorText`: What is wrong, in place of the help; null while it is fine.
- `Widget? label`: The label as a widget, in place of `labelText`'s text (see `TermTextField.label`).
- `Widget? hint`: The hint as a widget, in place of `hintText`, dim while nothing is chosen.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: the field is in error while it is given.
- `FocusNode? focusNode`
- `bool autofocus = false`

`TermSelect<T>.inline(…)`: A select on one line, as a config file lays one out: the label, then the chosen value and its `▾` in brackets; the menu opens under the brackets, as wide as they are. Also takes `int? labelCols`.

## Its pieces

`TermSelectItem<T>(…)`

- `required T value`: What choosing it sets.
- `required String label`: Its text: what a screen reader hears, and what a typed letter jumps by.
- `Widget? child`: What it shows in place of `label`'s text, in the menu and in the field once chosen: an icon and text, say.
- `String? detail`: Dim text beside it: what it means, a count.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            TermSelectItem(value: 'A4', label: 'A4'),
            TermSelectItem(value: 'A5', label: 'A5'),
            TermSelectItem(value: 'Letter', label: 'Letter'),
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
