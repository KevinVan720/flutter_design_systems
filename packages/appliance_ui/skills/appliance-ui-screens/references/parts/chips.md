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
- `VoidCallback? onDeleted`: Removes it; null: no remove key.
- `String? deleteLabel`: The remove key's name for a screen reader; null says the reader's word (`RawWidgetsLocalizations.tagInputDeleteLabel`, "Remove") and `label`.
- `Widget? icon`: A glyph before the text.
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
