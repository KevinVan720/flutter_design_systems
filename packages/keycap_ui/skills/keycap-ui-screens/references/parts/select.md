# Select: `KeycapSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`KeycapRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`KeycapCombobox`](combobox.md) for a list long enough to search.
- [`KeycapTagInput`](multi-select.md) for several answers.

## How it is made

`KeycapSelect<T>(…)`

- `required List<KeycapSelectItem<T>> items`: The choices.
- `required T? value`: The chosen value; null shows hint.
- `required ValueChanged<T>? onChanged`: Called with a new choice; null turns the select off.
- `String? labelText`: The text over the select.
- `Widget? label`: The label as a widget, in place of `labelText`'s text.
- `Widget? helper`: Help as a widget, in place of `helperText`'s.
- `Widget? error`: What is wrong as a widget, in place of `errorText`'s.
- `String? semanticLabel`: The select's name for a screen reader, when there is no `labelText`.
- `String? hintText`: Shown while nothing is chosen.
- `Widget? hint`: The hint as a widget, in place of `hintText`'s text.
- `String? helperText`: Help under the select.
- `String? errorText`: What is wrong, under the select.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool well = false`: Whether it lies in a well, as a form's text fields do, not on a key.

## Its pieces

`KeycapSelectItem<T>(…)`

- `required T value`: What choosing it gives.
- `required Widget label`: Its text.
- `bool enabled = true`: Whether it can be chosen.
- `String? semanticLabel`: What a screen reader and typing ahead read it as: `label`'s text when it is a `Text`.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            KeycapSelectItem(value: 'A4', label: Text('A4')),
            KeycapSelectItem(value: 'A5', label: Text('A5')),
            KeycapSelectItem(value: 'Letter', label: Text('Letter')),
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
