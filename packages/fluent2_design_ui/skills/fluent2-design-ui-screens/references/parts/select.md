# Select: `Fluent2Select`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`Fluent2RadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`Fluent2Combobox`](combobox.md) for a list long enough to search.
- [`Fluent2MultiSelect`](multi-select.md) for several answers.

## How it is made

`Fluent2Select<T>(…)`

- `required List<Fluent2Option<T>> options`: Paper sizes in menu order.
- `required T? value`: Currently committed paper size.
- `required ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? semanticLabel`: Visible name of the selection field.
- `String? prompt`: Shown while nothing is chosen; "Select an option" in the app's language when null.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `bool invalid = false`
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

`Fluent2Option<T>(value, label, …)`

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `String? secondary`: A second, grey text at the end.
- `bool enabled = true`: Whether it can be selected.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Select<String>(
          semanticLabel: 'Paper size',
          value: paper,
          options: const [
            Fluent2Option('A4', 'A4'),
            Fluent2Option('A5', 'A5'),
            Fluent2Option('Letter', 'Letter'),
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
