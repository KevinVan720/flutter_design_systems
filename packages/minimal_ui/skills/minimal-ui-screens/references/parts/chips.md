# Chips: `MinimalChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`MinimalTag`](tag.md) for a label that only informs.
- [`MinimalSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`MinimalMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`MinimalChip(label, …)`

- `Widget label`: Condition applied by the chip.
- `bool selected = false`: Whether the saved-items filter is active.
- `VoidCallback? onPressed`: Updates the filter when the reader activates the chip.
- `Widget? icon`: A glyph before the label, drawn at 14.
- `Widget? leading`: A drawn mark before the label in place of `icon`: a chip by status leads with `MinimalStatusIcon(status, size: 14)`.
- `int? count`: How many things the filter matches, in mono after the label.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalChip(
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
