# Select: `WeSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`WeRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`WeCombobox`](combobox.md) for a list long enough to search.
- [`WeTagInput`](multi-select.md) for several answers.

## How it is made

`WeSelect<T>(…)`

- `required List<WeSelectItem<T>> items`: The choices, in order.
- `required T? value`: The one chosen; null for none yet.
- `required ValueChanged<T>? onChanged`: Called with the choice made; null turns it off.
- `String? labelText`: Its name, before what is chosen.
- `String? hintText`: What stands in it while nothing is chosen.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether a choice has to be made.
- `FocusNode? focusNode`: Its focus; its own when null.
- `WidgetStatesController? statesController`: The field's states, to read or to set.
- `WeStyle? menuStyle`: The menu's look over `WeThemeData.menuStyle`.

`WeSelect<T>.pill(…)`: A small button that shows `value` and opens the choices in a menu. Also takes `String? semanticLabel`. Without `labelText`, `helperText`, `errorText`, `required`.

## Its pieces

`WeSelectItem<T>(…)`

- `required T value`: What it stands for.
- `required String label`: Its words.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            WeSelectItem(value: 'A4', label: 'A4'),
            WeSelectItem(value: 'A5', label: 'A5'),
            WeSelectItem(value: 'Letter', label: 'Letter'),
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
