# Select: `CyberdeckSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`CyberdeckRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`CyberdeckCombobox`](combobox.md) for a list long enough to search.
- [`CyberdeckTagInput`](multi-select.md) for several answers.

## How it is made

`CyberdeckSelect<T>(…)`

- `required List<CyberdeckSelectItem<T>> items`: Available options.
- `required T? value`: Currently selected value, or null for none.
- `required ValueChanged<T>? onChanged`: Called when an option is picked; null disables the select.
- `String? labelText`: Optional label above the select box.
- `String? hintText`: Placeholder text when `value` is null.
- `String? errorText`: Optional validation error message.
- `Widget? label`: The label above the select, any widget, in place of `labelText`.
- `Widget? hint`: What shows while `value` is null, any widget, in place of `hintText`.
- `Widget? error`: What is wrong, any widget, in place of `errorText`.
- `Widget Function(BuildContext, CyberdeckSelectItem<T>, Set<WidgetState>)? itemBuilder`: Builds an option's row content in the menu, in the row's states (its fill and text colour stay the look's); null: its `CyberdeckSelectItem.leading` and label, with a check when chosen.
- `CyberdeckStyle? menuStyle`: Overrides for its menu, over `CyberdeckThemeData.menuStyle`, as `CyberdeckMenu.style`.

## Its pieces

`CyberdeckSelectItem<T>(…)`

- `required T value`: Underlying value.
- `required Widget label`: Visible label: any widget, set in the body style.
- `String? semanticLabel`: What a screen reader calls it: `label`'s words when null.
- `Widget? leading`: Before the label, in the menu and the closed select: an icon, a swatch.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            CyberdeckSelectItem(value: 'A4', label: Text('A4')),
            CyberdeckSelectItem(value: 'A5', label: Text('A5')),
            CyberdeckSelectItem(value: 'Letter', label: Text('Letter')),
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
