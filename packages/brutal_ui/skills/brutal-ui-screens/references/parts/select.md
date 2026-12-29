# Select: `BrutalSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`BrutalRadio`](radio-group.md) for a few answers that can all be in view.
- [`BrutalCombobox`](combobox.md) for a list long enough to search.
- [`BrutalTagInput`](multi-select.md) for several answers.

## How it is made

`BrutalSelect<T>(…)`

- `required List<BrutalSelectItem<T>> items`: Paper sizes in menu order.
- `required T? value`: Currently committed paper size.
- `required ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? labelText`: Visible name of the selection field.
- `String? hintText`: What the box says while nothing is chosen.
- `String? helperText`: Help under the box.
- `String? errorText`: What is wrong, under the box in red.
- `Widget? label`: The label as a widget, over `labelText`; a `Text` reads as its text.
- `Widget? hint`: The hint as a widget, over `hintText`.
- `Widget? helper`: The help as a widget, over `helperText`.
- `Widget? error`: The error as a widget, over `errorText`; it marks the box as an error.
- `FocusNode? focusNode`

## Its pieces

`BrutalSelectItem<T>(…)`

- `required T value`: What choosing it sets.
- `required Widget label`: What it says.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            BrutalSelectItem(value: 'A4', label: Text('A4')),
            BrutalSelectItem(value: 'A5', label: Text('A5')),
            BrutalSelectItem(value: 'Letter', label: Text('Letter')),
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
