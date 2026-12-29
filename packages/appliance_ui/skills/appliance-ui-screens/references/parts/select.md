# Select: `ApplianceSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`ApplianceRadio`](radio-group.md) for a few answers that can all be in view.
- [`ApplianceCombobox`](combobox.md) for a list long enough to search.
- [`ApplianceTagInput`](multi-select.md) for several answers.

## How it is made

`ApplianceSelect<T>(…)`

- `required List<ApplianceSelectItem<T>> items`: Paper sizes in menu order.
- `required T? value`: Currently committed paper size.
- `required ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? labelText`: Visible name of the selection field.
- `String? semanticLabel`: The select's name for a screen reader when `labelText` is not shown.
- `String? hintText`: What the key says while nothing is chosen.
- `String? helperText`: Help under the key.
- `String? errorText`: What is wrong, under the key beside a red lamp.
- `Widget? label`: The label as a widget, drawn over `labelText`: a `Text` keeps the label's lettering, any other widget is drawn as given.
- `Widget? hint`: The hint as a widget, drawn over `hintText` while the field is empty: a `Text` in the hint's print, any other widget as given.
- `Widget? helper`: The help as a widget, drawn over `helperText`: a `Text` in the help's print, any other widget as given.
- `Widget? error`: The error as a widget, drawn over `errorText` beside the fault lamp; given, the field is in error.
- `FocusNode? focusNode`

## Its pieces

`ApplianceSelectItem<T>(…)`

- `required T value`: What choosing it sets.
- `required Widget label`: What it says: a `Text` in a menu row's print and, when chosen, on the key (its text also said to a screen reader and typed ahead to), or any widget as given.
- `Widget? leading`: A glyph before `label`, in the row's text colour at 18: in the open list and, when it is chosen, on the key.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            ApplianceSelectItem(value: 'A4', label: Text('A4')),
            ApplianceSelectItem(value: 'A5', label: Text('A5')),
            ApplianceSelectItem(value: 'Letter', label: Text('Letter')),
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
