# Chips: `GlossChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`GlossTag`](tag.md) for a label that only informs.
- [`GlossSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`GlossTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`GlossChip(…)`

- `required Widget label`: Its text.
- `required bool selected`: Whether it is on.
- `required ValueChanged<bool>? onSelected`: Called with the next state; null disables the chip.
- `Widget? icon`: An icon before the label, while it is off.
- `FocusNode? focusNode`: The focus node; null creates one.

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
