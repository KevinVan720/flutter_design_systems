# Select: `LacquerSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`LacquerRadio`](radio-group.md) for a few answers that can all be in view.
- [`LacquerCombobox`](combobox.md) for a list long enough to search.
- [`LacquerTagInput`](multi-select.md) for several answers.

## How it is made

`LacquerSelect<T>(…)`

- `required List<LacquerSelectItem<T>> items`: The choices.
- `required T? value`: The chosen value; null shows `hintText`.
- `required ValueChanged<T>? onChanged`: Called with a new choice; null turns the select off.
- `String? labelText`: The text over the select.
- `String? semanticLabel`: The select's name for a screen reader, when there is no `labelText`.
- `String? hintText`: The text shown while nothing is chosen.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it.
- `Widget? label`: The label, any widget, in place of `labelText`; a screen reader hears its `Text`'s text.
- `Widget? hint`: Shown while nothing is chosen, any widget, in place of `hintText`.
- `Widget? helper`: Help under it, any widget, in place of `helperText`.
- `Widget? error`: What is wrong under it, any widget, in place of `errorText`.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.

## Its pieces

`LacquerSelectItem<T>(…)`

- `required T value`: What choosing it gives.
- `required Widget label`: Its text.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            LacquerSelectItem(value: 'A4', label: Text('A4')),
            LacquerSelectItem(value: 'A5', label: Text('A5')),
            LacquerSelectItem(value: 'Letter', label: Text('Letter')),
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
