# Select: `ClaySelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`ClayRadio`](radio-group.md) for a few answers that can all be in view.
- [`ClayCombobox`](combobox.md) for a list long enough to search.
- [`ClayTagInput`](multi-select.md) for several answers.

## How it is made

`ClaySelect<T>(…)`

- `required List<ClaySelectItem<T>> items`: The choices.
- `required T? value`: The chosen value; hint shows when null.
- `required ValueChanged<T>? onChanged`: Called with the value chosen; null turns it off.
- `String? labelText`: The label above the key.
- `Widget? label`: The label above the field, as a widget: a `Text` takes Clay lettering.
- `String? hintText`: What the key says while nothing is chosen.
- `Widget? hint`: The hint in the empty field, as a widget.
- `String? helperText`: Help under the key.
- `Widget? helper`: Help under the field, as a widget.
- `String? errorText`: What is wrong, under the key in the danger text colour.
- `Widget? error`: What is wrong, as a widget, in the danger text colour; it replaces the help.
- `FocusNode? focusNode`

## Its pieces

`ClaySelectItem<T>(…)`

- `required T value`: The value it stands for.
- `required Widget label`: Its text.
- `Widget? leading`: A glyph before its text in the list.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClaySelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            ClaySelectItem(value: 'A4', label: Text('A4')),
            ClaySelectItem(value: 'A5', label: Text('A5')),
            ClaySelectItem(value: 'Letter', label: Text('Letter')),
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
