# Select: `LedgerSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`LedgerRadio`](radio-group.md) for a few answers that can all be in view.
- [`LedgerCombobox`](combobox.md) for a list long enough to search.
- [`LedgerMultiSelect`](multi-select.md) for several answers.

## How it is made

`LedgerSelect<T>(…)`

- `required List<LedgerSelectItem<T>> items`: Paper sizes in menu order.
- `required T? value`: Currently committed paper size.
- `required ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? labelText`: Visible name of the selection field.
- `String? hintText`: Shown while nothing is chosen; "Choose one" when null (in English: the shared text has no such prompt).
- `String? helperText`: Help under the rule.
- `String? errorText`: What is wrong, under the rule in the danger red.
- `bool isRequired = false`: Whether a choice must be made.
- `FocusNode? focusNode`: Its focus; the select's own when null.
- `bool autofocus = false`

## Its pieces

`LedgerSelectItem<T>(…)`

- `required T value`: What choosing it sets.
- `required String label`: Its text, in the field and in the list.
- `Widget? icon`: A Lucide glyph before its text in the list.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            LedgerSelectItem(value: 'A4', label: 'A4'),
            LedgerSelectItem(value: 'A5', label: 'A5'),
            LedgerSelectItem(value: 'Letter', label: 'Letter'),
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
