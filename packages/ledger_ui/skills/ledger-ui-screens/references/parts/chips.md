# Chips: `LedgerChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`LedgerTag`](tag.md) for a label that only informs.
- [`LedgerSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`LedgerMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`LedgerChip(label, …)`

- `Widget label`: Condition applied by the chip.
- `bool selected = false`: Whether the saved-items filter is active.
- `VoidCallback? onTap`: Updates the filter when the reader activates the chip.
- `Widget? icon`: A glyph before the text, drawn at 14.
- `int? count`: How many things it matches, after the text.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LedgerChip(
        Text('Saved'),
        selected: savedOnly,
        onTap: () => setState(() => savedOnly = !savedOnly),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
