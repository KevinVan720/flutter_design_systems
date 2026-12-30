# Select: `CarbonSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`CarbonRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`CarbonCombobox`](combobox.md) for a list long enough to search.
- [`CarbonTagInput`](multi-select.md) for several answers.

## How it is made

`CarbonSelect<T>(…)`

- `required List<CarbonSelectItem<T>> items`: Its choices.
- `required T? value`: The chosen value; null shows `hintText`.
- `required ValueChanged<T>? onChanged`: Called with the value chosen; null turns it off.
- `String? labelText`: The label above it.
- `Widget? label`: What the field is, drawn over it in place of `labelText`.
- `String? hintText`: Text shown while nothing is chosen.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: Help under it.
- `Widget? helper`: Help under it, in place of `helperText`.
- `String? errorText`: What is wrong, under it.
- `Widget? error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `String? semanticLabel`: Its name for a screen reader when there is no `labelText`.
- `CarbonStyle? menuStyle`: Overrides for the list it opens, over `CarbonThemeData.menuStyle`: the panel's fill, line, outline, shadows and size (a `RawStyle.maximumSize` height its tallest, 360 of its own); each row's overlay, text, icons, padding and height, for the row's state.

## Its pieces

`CarbonSelectItem<T>(…)`

- `required T value`: What choosing it means.
- `required String label`: Its text: its name to a screen reader, and what the closed field shows when it is chosen.
- `bool enabled = true`: Whether it can be chosen.
- `Widget? child`: What its row in the open list shows, in place of `label`'s words.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            CarbonSelectItem(value: 'A4', label: 'A4'),
            CarbonSelectItem(value: 'A5', label: 'A5'),
            CarbonSelectItem(value: 'Letter', label: 'Letter'),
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
