# Chips: `TermChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`TermTag`](tag.md) for a label that only informs.
- [`TermToggleGroup`](segmented-control.md) when exactly one is always on.
- [`TermTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`TermChip(…)`

- `required Widget label`: Condition applied by the chip.
- `required bool selected`: Whether the saved-items filter is active.
- `required ValueChanged<bool>? onSelected`: Updates the filter when the reader activates the chip.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermChip(
        label: Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
