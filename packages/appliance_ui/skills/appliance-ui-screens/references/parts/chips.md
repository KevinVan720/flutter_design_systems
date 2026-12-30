# Chips: `ApplianceChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`ApplianceTag`](tag.md) for a label that only informs.
- [`ApplianceSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ApplianceTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`ApplianceChip(label, …)`

- `Widget label`: Condition applied by the chip.
- `bool? selected`: Whether the saved-items filter is active.
- `ValueChanged<bool>? onSelected`: Updates the filter when the reader activates the chip.
- `VoidCallback? onDeleted`: Called by the button to remove it; null shows no button.
- `String? deleteLabel`: The name of the button that removes it, for a screen reader; null says "Remove" in the user's language, with `label`.
- `Widget? icon`: An icon before the label.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceChip(
        Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
