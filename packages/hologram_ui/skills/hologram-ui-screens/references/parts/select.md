# Select: `HologramSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`HologramRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`HologramCombobox`](combobox.md) for a list long enough to search.
- [`HologramMultiSelect`](multi-select.md) for several answers.

## How it is made

`HologramSelect<T>(…)`

- `required List<HologramSelectItem<T>> items`: The options: `HologramSelectItem`s, each a value and its words.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the value chosen; null turns it off.
- `String? labelText`: The label over it.
- `String? hintText`: Words shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool required = false`: Whether it has to be filled in.
- `FocusNode? focusNode`: The focus node; null creates one.
- `RawStyle? menuStyle`: Overrides for the list, over `HologramThemeData.menuStyle`.

## Its pieces

`HologramSelectItem<T>(…)`

- `required T value`: The value it chooses.
- `required String label`: Its words.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            HologramSelectItem(value: 'A4', label: 'A4'),
            HologramSelectItem(value: 'A5', label: 'A5'),
            HologramSelectItem(value: 'Letter', label: 'Letter'),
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
