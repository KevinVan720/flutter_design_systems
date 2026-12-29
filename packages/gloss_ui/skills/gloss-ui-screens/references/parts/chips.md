# Chips: `GlossChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`GlossTag`](tag.md) for a label that only informs.
- [`GlossSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`GlossTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`GlossChip(…)`

- `required Widget label`: Condition applied by the chip.
- `required bool selected`: Whether the saved-items filter is active.
- `required ValueChanged<bool>? onSelected`: Updates the filter when the reader activates the chip.
- `Widget? icon`: A glyph before the text, when it is not chosen.
- `FocusNode? focusNode`

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossChip(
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
