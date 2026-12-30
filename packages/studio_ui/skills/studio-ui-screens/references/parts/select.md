# Select: `StudioSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`StudioRadio`](radio-group.md) for a few answers that can all be in view.
- [`StudioCombobox`](combobox.md) for a list long enough to search.
- [`StudioTagInput`](multi-select.md) for several answers.

## How it is made

`StudioSelect<T>(…)`

- `required List<StudioSelectItem<T>> items`: Paper sizes in menu order.
- `required T? value`: Currently committed paper size.
- `required ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? labelText`: Visible name of the selection field.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `Widget? helper`: The note under it as a widget, in `helperText`'s place (the widget wins).
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `FocusNode? focusNode`
- `Widget Function(BuildContext, T)? optionBuilder`: An option's text in the list and in the window when chosen, in place of its `StudioSelectItem.label` (which stays its name for typeahead and a screen reader): a `Text` in the row's lettering, or any widget.

## Its pieces

`StudioSelectItem<T>(…)`

- `required T value`: What choosing it sets.
- `required String label`: What it is called.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            StudioSelectItem(value: 'A4', label: 'A4'),
            StudioSelectItem(value: 'A5', label: 'A5'),
            StudioSelectItem(value: 'Letter', label: 'Letter'),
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
