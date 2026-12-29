# Chips: `ExpressiveChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`ExpressiveTag`](tag.md) for a label that only informs.
- [`ExpressiveSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ExpressiveMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`ExpressiveChip(label, …)`

- `Widget label`: Condition applied by the chip.
- `VoidCallback? onPressed`: Updates the filter when the reader activates the chip.
- `bool? selected`: Whether the saved-items filter is active.
- `VoidCallback? onDeleted`: Removes an input chip: shows the trailing close glyph as its own target.
- `String? deleteLabel`: What a screen reader calls the remove target (Material's `deleteButtonTooltipMessage`); "Remove `label`" when null.
- `Widget? icon`: The leading glyph (a filter chip shows the check in its place while selected).
- `bool enabled = true`: Whether the chip takes input; disabled colours when false.
- `FocusNode? focusNode`: The focus node of its press target; null lets the target keep its own.
- `bool autofocus = false`: Whether it takes focus when first built.

`ExpressiveChip.assist(…)`: An assist chip. Also takes `Widget? trailingIcon`, `bool elevated = false`. Without `selected`, `onDeleted`, `deleteLabel`.

`ExpressiveChip.filter(…)`: A filter chip: `onPressed` flips `selected`. Also takes `Widget? trailingIcon`, `bool elevated = false`, `bool morph = false`. Without `onDeleted`, `deleteLabel`.

`ExpressiveChip.input(…)`: An input chip. Also takes `Widget? avatar`, `bool morph = false`.

`ExpressiveChip.suggestion(…)`: A suggestion chip. Also takes `bool elevated = false`. Without `selected`, `onDeleted`, `deleteLabel`.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveChip.filter(
        Text('Saved'),
        selected: savedOnly,
        onPressed: () => setState(() => savedOnly = !savedOnly),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
