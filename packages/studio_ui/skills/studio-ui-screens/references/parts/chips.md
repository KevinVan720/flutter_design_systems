# Chips: `StudioChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`StudioTag`](tag.md) for a label that only informs.
- [`StudioSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`StudioTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`StudioChip(…)`

- `required Widget label`: Condition applied by the chip.
- `bool selected = false`: Whether the saved-items filter is active.
- `ValueChanged<bool>? onSelected`: Updates the filter when the reader activates the chip.
- `VoidCallback? onDeleted`: Called by the button to remove it; null has no such button.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be used.
- `String? deleteLabel`: The name of the button to remove it, for a screen reader, which reads the label after it; null says "Remove" in the user's language.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioChip(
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
